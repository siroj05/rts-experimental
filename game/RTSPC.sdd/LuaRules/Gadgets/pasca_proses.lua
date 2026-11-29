function gadget:GetInfo()
    return {
        name = "Post FX",
        desc = "Screen-space ambient occlusion, deferred explosion lights, bloom",
        layer = 1000,
        enabled = true,
    }
end

-- Pasca-proses layar (✅ user 2026-11-29: "mulai AO + bloom, trus lampu ledakan yang ikut nerangin badan unit").
-- G-buffer medan engine mati (AllowDeferredMapRendering=0), jadi semua lapisan memakai salinan depth buffer layar:
-- posisi dunia dibangun ulang lewat cameraViewProjInv (uniform buffer engine), normal dari turunan posisi. Satu
-- sumber untuk medan, unit, bangunan, dan bangkai.
--   1. AO: 12 sampel setengah bola per piksel di tekstur setengah resolusi, lalu dikalikan ke layar (diburamkan).
--   2. Lampu ledakan: kuad layar per lampu, warna = layar x (1 + cahaya x lambert x redaman). Menerangi tanah dan
--      badan unit (lampu bawaan Recoil AddMapLight/AddModelLight tidak berefek, uji A/B 2026-11-29).
--   3. Bloom: ambang terang -> 1/4 resolusi -> blur Gauss terpisah 2 putaran -> ditambahkan.
-- Saklar springsettings: RTSPC_AO, RTSPC_Bloom, RTSPC_LampuLedakan (1 = nyala, bawaan).

if gadgetHandler:IsSyncedCode() then return false end

local sp = Spring
local GL_DEPTH_COMPONENT24 = 0x81A6
local pakaiAO = sp.GetConfigInt("RTSPC_AO", 1) == 1
local pakaiBloom = sp.GetConfigInt("RTSPC_Bloom", 1) == 1
local pakaiLampu = sp.GetConfigInt("RTSPC_LampuLedakan", 1) == 1
local debugAO = sp.GetConfigInt("RTSPC_DebugAO", 0) == 1 -- uji: tampilkan buffer AO saja

local vsx, vsy = 0, 0
local depthTex, warnaTex, aoTex, bloomA, bloomB
local aoShader, aoGabung, lampuShader, terangShader, blurShader, bloomGabung
local loc = {}
local lampu = {}

local kepala = [[
#version 420 compatibility
#extension GL_ARB_uniform_buffer_object : require
#extension GL_ARB_shading_language_420pack : require
]]

-- Rentang depth: engine memakai glClipControl 0..1 bila didukung (cara yang sama dicek shader BAR).
kepala = kepala .. "#define DEPTH_CLIP01 " .. ((Platform and Platform.glSupportClipSpaceControl) and "1" or "0") .. "\n"

local function uboDef()
    return (gl.GetEngineUniformBufferDef and (gl.GetEngineUniformBufferDef(0) .. "\n" .. gl.GetEngineUniformBufferDef(1))) or ""
end

local vertexLayar = [[
out vec2 uv;
void main() {
    uv = gl_Vertex.xy * 0.5 + 0.5;
    gl_Position = vec4(gl_Vertex.xy, 0.0, 1.0);
}
]]

-- Posisi dunia dari depth (NDC z -1..1).
local fungsiPosisi = [[
uniform sampler2D depthTex;
vec3 posisiDunia(vec2 t) {
    float d = texture(depthTex, t).r;
#if DEPTH_CLIP01
    vec4 p = cameraViewProjInv * vec4(t * 2.0 - 1.0, d, 1.0);
#else
    vec4 p = cameraViewProjInv * vec4(t * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
#endif
    return p.xyz / p.w;
}
]]

local function buatShader(nama, def)
    local s = gl.CreateShader(def)
    if not s then
        sp.Echo("Post FX: shader " .. nama .. " gagal", gl.GetShaderLog())
    end
    return s
end

local function buatSemuaShader()
    local ubo = uboDef()
    aoShader = buatShader("ao", {
        vertex = kepala .. vertexLayar,
        fragment = kepala .. ubo .. fungsiPosisi .. [[
in vec2 uv;
uniform float radius;
const int N = 12;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void main() {
    float d = texture(depthTex, uv).r;
    if (d >= 0.99999) { gl_FragColor = vec4(1.0); return; }
    vec3 P = posisiDunia(uv);
    vec3 Nn = normalize(cross(dFdx(P), dFdy(P)));
    vec3 keKamera = cameraViewInv[3].xyz - P;
    if (dot(Nn, keKamera) < 0.0) Nn = -Nn;
    // basis tangen acak per piksel
    float a0 = acak(gl_FragCoord.xy) * 6.2831853;
    vec3 T = normalize(cross(Nn, abs(Nn.y) < 0.9 ? vec3(0, 1, 0) : vec3(1, 0, 0)));
    vec3 B = cross(Nn, T);
    vec3 Tr = T * cos(a0) + B * sin(a0);
    vec3 Br = cross(Nn, Tr);
    float zP = (cameraView * vec4(P, 1.0)).z;
    float tutup = 0.0;
    for (int i = 0; i < N; i++) {
        float fi = float(i);
        float sudut = fi * 2.3999632;
        float r = (fi + 0.5) / float(N);
        float h = sqrt(1.0 - r);
        vec3 arah = Tr * (cos(sudut) * sqrt(r)) + Br * (sin(sudut) * sqrt(r)) + Nn * h;
        vec3 S = P + arah * radius * mix(0.2, 1.0, r * r);
        vec4 c = cameraViewProj * vec4(S, 1.0);
        vec2 t = c.xy / c.w * 0.5 + 0.5;
        if (t.x < 0.0 || t.y < 0.0 || t.x > 1.0 || t.y > 1.0) continue;
        float zScene = (cameraView * vec4(posisiDunia(t), 1.0)).z;
        float zS = (cameraView * vec4(S, 1.0)).z;
        float jarak = smoothstep(0.0, 1.0, radius / max(abs(zP - zScene), 0.001));
        tutup += (zScene > zS + 0.6 ? 1.0 : 0.0) * jarak;
    }
    float ao = 1.0 - tutup / float(N);
    gl_FragColor = vec4(vec3(ao), 1.0);
}
]],
        uniformInt = {depthTex = 0},
    })
    aoGabung = buatShader("aoGabung", {
        vertex = kepala .. vertexLayar,
        fragment = kepala .. [[
in vec2 uv;
uniform sampler2D aoTex;
uniform sampler2D depthTex;
uniform vec2 piksel;
uniform float kuat;
void main() {
    if (texture(depthTex, uv).r >= 0.99999) discard;
    float s = 0.0;
    for (int x = -2; x <= 2; x++)
        for (int y = -2; y <= 2; y++)
            s += texture(aoTex, uv + vec2(x, y) * piksel).r;
    float ao = s / 25.0;
    ao = mix(1.0, ao, kuat);
    gl_FragColor = vec4(vec3(ao), 1.0);
}
]],
        uniformInt = {aoTex = 0, depthTex = 1},
    })
    lampuShader = buatShader("lampu", {
        vertex = kepala .. [[
out vec2 uv;
void main() {
    gl_Position = vec4(gl_Vertex.xy, 0.0, 1.0);
    uv = gl_Vertex.xy * 0.5 + 0.5;
}
]],
        fragment = kepala .. ubo .. fungsiPosisi .. [[
in vec2 uv;
uniform vec4 lampuPos; // xyz, radius
uniform vec3 lampuWarna;
void main() {
    float d = texture(depthTex, uv).r;
    if (d >= 0.99999) discard;
    vec3 P = posisiDunia(uv);
    vec3 L = lampuPos.xyz - P;
    float jarak = length(L);
    if (jarak > lampuPos.w) discard;
    vec3 Nn = normalize(cross(dFdx(P), dFdy(P)));
    if (dot(Nn, cameraViewInv[3].xyz - P) < 0.0) Nn = -Nn;
    float redam = 1.0 - (jarak * jarak) / (lampuPos.w * lampuPos.w);
    redam *= redam;
    float lambert = max(dot(Nn, L / max(jarak, 0.001)), 0.0) * 0.85 + 0.15;
    gl_FragColor = vec4(lampuWarna * redam * lambert, 1.0);
}
]],
        uniformInt = {depthTex = 0},
    })
    terangShader = buatShader("terang", {
        vertex = kepala .. vertexLayar,
        fragment = kepala .. [[
in vec2 uv;
uniform sampler2D warnaTex;
uniform vec2 piksel;
uniform float ambang;
void main() {
    vec3 c = vec3(0.0);
    for (int x = -1; x <= 1; x += 2)
        for (int y = -1; y <= 1; y += 2)
            c += texture(warnaTex, uv + vec2(x, y) * piksel).rgb;
    c *= 0.25;
    float l = max(c.r, max(c.g, c.b));
    float w = smoothstep(ambang, 1.0, l);
    gl_FragColor = vec4(c * w, 1.0);
}
]],
        uniformInt = {warnaTex = 0},
    })
    blurShader = buatShader("blur", {
        vertex = kepala .. vertexLayar,
        fragment = kepala .. [[
in vec2 uv;
uniform sampler2D sumber;
uniform vec2 arah;
void main() {
    vec3 c = texture(sumber, uv).rgb * 0.2270270;
    c += texture(sumber, uv + arah * 1.3846154).rgb * 0.3162162;
    c += texture(sumber, uv - arah * 1.3846154).rgb * 0.3162162;
    c += texture(sumber, uv + arah * 3.2307692).rgb * 0.0702703;
    c += texture(sumber, uv - arah * 3.2307692).rgb * 0.0702703;
    gl_FragColor = vec4(c, 1.0);
}
]],
        uniformInt = {sumber = 0},
    })
    bloomGabung = buatShader("bloomGabung", {
        vertex = kepala .. vertexLayar,
        fragment = kepala .. [[
in vec2 uv;
uniform sampler2D bloomTex;
uniform float kuat;
void main() {
    gl_FragColor = vec4(texture(bloomTex, uv).rgb * kuat, 1.0);
}
]],
        uniformInt = {bloomTex = 0},
    })
    if aoShader then loc.radius = gl.GetUniformLocation(aoShader, "radius") end
    if aoGabung then
        loc.aoPiksel = gl.GetUniformLocation(aoGabung, "piksel")
        loc.aoKuat = gl.GetUniformLocation(aoGabung, "kuat")
    end
    if lampuShader then
        loc.lampuPos = gl.GetUniformLocation(lampuShader, "lampuPos")
        loc.lampuWarna = gl.GetUniformLocation(lampuShader, "lampuWarna")
    end
    if terangShader then
        loc.terangPiksel = gl.GetUniformLocation(terangShader, "piksel")
        loc.ambang = gl.GetUniformLocation(terangShader, "ambang")
    end
    if blurShader then loc.arah = gl.GetUniformLocation(blurShader, "arah") end
    if bloomGabung then loc.bloomKuat = gl.GetUniformLocation(bloomGabung, "kuat") end
end

local function hapusTekstur()
    for _, t in ipairs({depthTex, warnaTex, aoTex, bloomA, bloomB}) do gl.DeleteTexture(t) end
    depthTex, warnaTex, aoTex, bloomA, bloomB = nil, nil, nil, nil, nil
end

local function buatTekstur()
    hapusTekstur()
    vsx, vsy = gl.GetViewSizes()
    local linear = {border = false, min_filter = GL.LINEAR, mag_filter = GL.LINEAR,
        wrap_s = GL.CLAMP_TO_EDGE, wrap_t = GL.CLAMP_TO_EDGE}
    depthTex = gl.CreateTexture(vsx, vsy, {border = false, format = GL_DEPTH_COMPONENT24,
        min_filter = GL.NEAREST, mag_filter = GL.NEAREST, wrap_s = GL.CLAMP_TO_EDGE, wrap_t = GL.CLAMP_TO_EDGE})
    warnaTex = gl.CreateTexture(vsx, vsy, linear)
    local fbo = {border = false, min_filter = GL.LINEAR, mag_filter = GL.LINEAR,
        wrap_s = GL.CLAMP_TO_EDGE, wrap_t = GL.CLAMP_TO_EDGE, fbo = true}
    aoTex = gl.CreateTexture(math.floor(vsx / 2), math.floor(vsy / 2), fbo)
    bloomA = gl.CreateTexture(math.floor(vsx / 4), math.floor(vsy / 4), fbo)
    bloomB = gl.CreateTexture(math.floor(vsx / 4), math.floor(vsy / 4), fbo)
end

-- Lampu ledakan dari gadget efek (efek_tempur_v2.lua). born: detik waktu game; r: radius elmo; life: detik.
GG.lampuLedakan = function(born, x, y, z, r, life, kuat, warna)
    if not pakaiLampu or not lampuShader or #lampu >= 96 then return false end
    lampu[#lampu + 1] = {born = born, x = x, y = y, z = z, r = r, life = life, kuat = kuat or 1,
        warna = warna or {1.0, .55, .2}}
    return true
end

function gadget:Initialize()
    if not gl.CreateShader or not gl.GetEngineUniformBufferDef then
        sp.Echo("Post FX: GL4 shader not available, disabled")
        GG.lampuLedakan = nil
        gadgetHandler:RemoveGadget()
        return
    end
    buatSemuaShader()
    if not lampuShader then GG.lampuLedakan = nil end
    buatTekstur()
end

function gadget:ViewResize()
    buatTekstur()
end

function gadget:Shutdown()
    GG.lampuLedakan = nil
    hapusTekstur()
    for _, s in ipairs({aoShader, aoGabung, lampuShader, terangShader, blurShader, bloomGabung}) do
        if s then gl.DeleteShader(s) end
    end
end

local function layarPenuh()
    gl.TexRect(-1, -1, 1, 1, false, true)
end

local function kuadLayar(x0, y0, x1, y1)
    gl.TexRect(x0, y0, x1, y1, false, true)
end

local function gambarLampu(now)
    local n = 0
    local kanan = sp.GetCameraVectors().right
    for _, p in ipairs(lampu) do
        local u = (now - p.born) / p.life
        if u < 1 then
            n = n + 1
            lampu[n] = p
            if u >= 0 and sp.IsSphereInView(p.x, p.y, p.z, p.r) then
                local naik = math.min(1, (now - p.born) / .08)
                local k = p.kuat * naik * (1 - u)^2
                -- kotak layar yang menutup bola lampu
                local cx, cy, cz = sp.WorldToScreenCoords(p.x, p.y, p.z)
                local ex, ey = sp.WorldToScreenCoords(p.x + kanan[1] * p.r, p.y + kanan[2] * p.r, p.z + kanan[3] * p.r)
                local rpx = math.sqrt((ex - cx)^2 + (ey - cy)^2) * 1.6 + 8
                local x0, y0 = (cx - rpx) / vsx * 2 - 1, (cy - rpx) / vsy * 2 - 1
                local x1, y1 = (cx + rpx) / vsx * 2 - 1, (cy + rpx) / vsy * 2 - 1
                if cz < 1 then x0, y0, x1, y1 = -1, -1, 1, 1 end
                gl.Uniform(loc.lampuPos, p.x, p.y, p.z, p.r)
                gl.Uniform(loc.lampuWarna, p.warna[1] * k, p.warna[2] * k, p.warna[3] * k)
                kuadLayar(math.max(-1, x0), math.max(-1, y0), math.min(1, x1), math.min(1, y1))
            end
        end
    end
    for i = #lampu, n + 1, -1 do lampu[i] = nil end
end

function gadget:DrawScreenEffects()
    if not depthTex then return end
    local adaLampu = pakaiLampu and lampuShader and #lampu > 0
    if not (pakaiAO and aoShader) and not adaLampu and not (pakaiBloom and terangShader) then return end
    gl.CopyToTexture(depthTex, 0, 0, 0, 0, vsx, vsy)

    gl.MatrixMode(GL.PROJECTION); gl.PushMatrix(); gl.LoadIdentity()
    gl.MatrixMode(GL.MODELVIEW); gl.PushMatrix(); gl.LoadIdentity()
    gl.DepthTest(false)
    gl.DepthMask(false)
    gl.Color(1, 1, 1, 1)

    if pakaiAO and aoShader and aoGabung then
        gl.Blending(false)
        gl.RenderToTexture(aoTex, function()
            gl.UseShader(aoShader)
            gl.Uniform(loc.radius, 16.0) -- elmo (2 m)
            gl.Texture(0, depthTex)
            layarPenuh()
        end)
        gl.UseShader(aoGabung)
        gl.Uniform(loc.aoPiksel, 2 / vsx, 2 / vsy)
        gl.Uniform(loc.aoKuat, .85)
        gl.Texture(0, aoTex)
        gl.Texture(1, depthTex)
        gl.Blending(GL.ZERO, GL.SRC_COLOR)
        if debugAO then gl.Blending(false) end
        layarPenuh()
        gl.Texture(1, false)
    end

    if adaLampu then
        gl.UseShader(lampuShader)
        gl.Texture(0, depthTex)
        gl.Blending(GL.DST_COLOR, GL.ONE)
        gambarLampu((sp.GetGameFrame() + sp.GetFrameTimeOffset()) / Game.gameSpeed)
    end

    if pakaiBloom and terangShader and blurShader and bloomGabung then
        gl.Texture(0, false)
        gl.CopyToTexture(warnaTex, 0, 0, 0, 0, vsx, vsy)
        gl.Blending(false)
        local bx, by = math.floor(vsx / 4), math.floor(vsy / 4)
        gl.RenderToTexture(bloomA, function()
            gl.UseShader(terangShader)
            gl.Uniform(loc.terangPiksel, 1 / vsx, 1 / vsy)
            gl.Uniform(loc.ambang, .72)
            gl.Texture(0, warnaTex)
            layarPenuh()
        end)
        gl.UseShader(blurShader)
        for _ = 1, 2 do
            gl.RenderToTexture(bloomB, function()
                gl.Uniform(loc.arah, 1 / bx, 0)
                gl.Texture(0, bloomA)
                layarPenuh()
            end)
            gl.RenderToTexture(bloomA, function()
                gl.Uniform(loc.arah, 0, 1 / by)
                gl.Texture(0, bloomB)
                layarPenuh()
            end)
        end
        gl.UseShader(bloomGabung)
        gl.Uniform(loc.bloomKuat, .55)
        gl.Texture(0, bloomA)
        gl.Blending(GL.ONE, GL.ONE)
        layarPenuh()
    end

    gl.UseShader(0)
    gl.Texture(0, false)
    gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
    gl.MatrixMode(GL.PROJECTION); gl.PopMatrix()
    gl.MatrixMode(GL.MODELVIEW); gl.PopMatrix()
end
