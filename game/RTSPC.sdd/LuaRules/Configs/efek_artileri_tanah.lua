-- Adaptasi demo Blender artileri 2×. Atlas hanya berisi debu, dan pasir diputar sebagai mesh instans.
local sp = Spring
local M = {}
local atlas = "bitmaps/fx/artileri-tanah-debu.png"
local motion = "bitmaps/fx/artileri-tanah-pasir.bin"
local count = 2180
local duration, flashLife = 3, .125
local half, offset = 136, 28.8 -- kamera bake 34 m, pusat proyeksi +3,6 m; 8 elmo/m
local impacts = {}
local particleShader, dustShader, vao, positions, faces, instances
local originLoc, clockLoc, slopeLoc, frontLoc, tileLoc

function M.Initialize()
    if not gl.GetVBO or not gl.GetVAO or not gl.GetEngineUniformBufferDef then return end
    local data = VFS.LoadFile(motion)
    if not data or #data ~= count * 64 or not VFS.FileExists(atlas) then return end
    local matrices = gl.GetEngineUniformBufferDef(0)
    if not matrices then return end

    particleShader = gl.CreateShader({
        vertex = "#version 430 core\n" .. matrices .. [[
layout(location = 0) in vec3 vertex;
layout(location = 1) in vec4 start;
layout(location = 2) in vec4 finish;
layout(location = 3) in vec4 form;
layout(location = 4) in vec4 color;
uniform vec3 center;
uniform float clock;
uniform vec2 slope;
uniform int front;
out vec3 tint;

void main() {
    float time = clock - start.w;
    float age = clamp(time / finish.w, 0.0, 1.0);
    float rest = max(0.0, time - finish.w);
    float fade = max(0.0, 1.0 - rest / mix(.65, .17, form.z));
    if (time < 0.0 || fade <= 0.0) {
        gl_Position = vec4(0.0, 0.0, 2.0, 1.0);
        return;
    }
    vec3 pos = mix(start.xyz, finish.xyz, 1.0 - pow(1.0 - age, 1.36));
    pos.y = mix(start.y, finish.y, age) + form.x * 4.0 * age * (1.0 - age) + dot(pos.xz, slope);
    bool towardCamera = dot(pos, normalize(cameraViewInv[3].xyz - center)) >= 3.5;
    if (towardCamera != (front != 0)) {
        gl_Position = vec4(0.0, 0.0, 2.0, 1.0);
        return;
    }
    vec3 piece = vertex * vec3(1.0, mix(1.2, 1.25 + .85 * (1.0 - age), form.z), .71);
    float angle = float(gl_InstanceID) * 2.39996 + age * 8.0;
    float c = cos(angle), s = sin(angle);
    piece.xz = mat2(c, s, -s, c) * piece.xz;
    piece.yz = mat2(c, s, -s, c) * piece.yz;
    tint = color.rgb * (.84 + .16 * vertex.y + .12 * cos(angle) + .11 * form.z);
    gl_Position = cameraViewProj * vec4(center + pos + piece * form.y * fade * mix(1.0, 1.22, form.z), 1.0);
}
]],
        fragment = [[#version 430 core
in vec3 tint;
out vec4 fragColor;
void main() { fragColor = vec4(tint, 1.0); }
]],
    })
    if not particleShader then
        sp.Echo("Artillery ground FX (particles): " .. gl.GetShaderLog())
        return
    end
    dustShader = gl.CreateShader({
        vertex = [[#version 150 compatibility
out vec2 uv;
void main() {
    uv = gl_MultiTexCoord0.st;
    gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
}
]],
        fragment = [[#version 150 compatibility
uniform sampler2D atlas;
uniform float tile;
in vec2 uv;
out vec4 fragColor;
vec4 layer(float i) {
    vec2 offset = vec2(mod(i, 8.0), floor(i / 8.0));
    vec2 localUV = (vec2(.5) + uv * 255.0) / 256.0;
    vec4 rgba = texture(atlas, (offset + localUV) / vec2(8.0, 4.0));
    return vec4(rgba.rgb * rgba.a, rgba.a);
}
void main() {
    float i = floor(tile);
    fragColor = mix(layer(i), layer(min(i+1.0, 31.0)), fract(tile));
}
]],
        uniformInt = {atlas = 0},
    })
    if not dustShader then
        sp.Echo("Artillery ground FX (dust): " .. gl.GetShaderLog())
        return
    end
    originLoc = gl.GetUniformLocation(particleShader, "center")
    clockLoc = gl.GetUniformLocation(particleShader, "clock")
    slopeLoc = gl.GetUniformLocation(particleShader, "slope")
    frontLoc = gl.GetUniformLocation(particleShader, "front")
    tileLoc = gl.GetUniformLocation(dustShader, "tile")

    positions = gl.GetVBO(GL.ARRAY_BUFFER, false)
    faces = gl.GetVBO(GL.ELEMENT_ARRAY_BUFFER, false)
    instances = gl.GetVBO(GL.ARRAY_BUFFER, false)
    local batch = gl.GetVAO()
    if not positions or not faces or not instances or not batch then return end
    positions:Define(6, {{id = 0, name = "vertex", size = 3}})
    positions:Upload({0, 1.1, 0, 0, -.87, 0, -.65, -.035, -.45, .86, .06, -.42,
        .54, .13, .75, -.74, -.14, .49})
    faces:Define(24, GL.UNSIGNED_INT)
    faces:Upload({0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 2, 1, 3, 2, 1, 4, 3, 1, 5, 4, 1, 2, 5})
    instances:Define(count, {
        {id = 1, name = "start", size = 4}, {id = 2, name = "finish", size = 4},
        {id = 3, name = "form", size = 4}, {id = 4, name = "color", size = 4},
    })
    instances:Upload(VFS.UnpackF32(data, 1, count * 16))
    batch:AttachVertexBuffer(positions)
    batch:AttachIndexBuffer(faces)
    batch:AttachInstanceBuffer(instances)
    vao = batch
end

function M.Shutdown()
    if vao then vao:Delete() end
    if positions then positions:Delete() end
    if faces then faces:Delete() end
    if instances then instances:Delete() end
    if particleShader then gl.DeleteShader(particleShader) end
    if dustShader then gl.DeleteShader(dustShader) end
end

function M.Add(x, y, z, frame)
    if not vao then return false end
    local nx, ny, nz = sp.GetGroundNormal(x, z)
    local sx, sz = 0, 0
    if ny and ny > .4 then
        sx = math.max(-.40, math.min(.40, -nx / ny))
        sz = math.max(-.40, math.min(.40, -nz / ny))
    end
    local born = frame / Game.gameSpeed
    if #impacts >= 24 then table.remove(impacts, 1) end
    impacts[#impacts + 1] = {x = x, y = y, z = z, born = born, sx = sx, sz = sz}
    if GG.lampuLedakan then
        GG.lampuLedakan(born, x, y + 8, z, 27, flashLife, 1.75, {1, .78, .48})
    end
    return true
end

local function flash(fade)
    gl.Color(1, .85, .53, fade)
    gl.Vertex(0, 0, 0)
    gl.Color(1, .66, .31, 0)
    for i = 0, 24 do
        local angle = i * math.pi / 12
        gl.Vertex(10 * math.cos(angle), 7 * math.sin(angle), 0)
    end
end

local function drawParticles(visible, front)
    gl.DepthMask(true)
    gl.Blending(false)
    gl.UseShader(particleShader)
    gl.UniformInt(frontLoc, front)
    for _, p in ipairs(visible) do
        gl.Uniform(originLoc, p.x, p.y, p.z)
        gl.Uniform(slopeLoc, p.sx, p.sz)
        gl.Uniform(clockLoc, p.age)
        vao:DrawElements(GL.TRIANGLES, 24, 0, count)
    end
    gl.UseShader(0)
end

function M.Draw()
    if #impacts == 0 then return end
    local time = (sp.GetGameFrame() + (sp.GetFrameTimeOffset() or 0)) / Game.gameSpeed
    local cx, cy, cz = sp.GetCameraPosition()
    local visible = {}
    for i = #impacts, 1, -1 do
        local p = impacts[i]
        p.age = math.max(0, time - p.born)
        if p.age >= duration then
            table.remove(impacts, i)
        elseif sp.IsSphereInView(p.x, p.y + 24, p.z, half) then
            p.distance = (p.x-cx)^2 + (p.y-cy)^2 + (p.z-cz)^2
            visible[#visible + 1] = p
        end
    end
    if #visible == 0 then return end

    gl.DepthTest(true)
    drawParticles(visible, 0)

    table.sort(visible, function(a, b) return a.distance > b.distance end)
    gl.DepthMask(false)
    gl.Blending(GL.ONE, GL.ONE_MINUS_SRC_ALPHA)
    gl.Texture(atlas)
    gl.UseShader(dustShader)
    for _, p in ipairs(visible) do
        if p.age >= .04 then
            gl.Uniform(tileLoc, p.age / duration * 31)
            -- Geser bidang debu ke kamera agar bagian bawah tidak teriris permukaan.
            -- Skala ikut menyusut agar posisi dan lebar di layar tetap sama.
            local shift = math.min(.24, 54 / math.max(1, math.sqrt(p.distance)))
            gl.PushMatrix()
            gl.Translate(p.x + (cx - p.x) * shift, p.y + (cy - p.y) * shift, p.z + (cz - p.z) * shift)
            gl.Billboard()
            gl.Scale(1 - shift, 1 - shift, 1)
            gl.TexRect(-half, offset - half, half, offset + half, 0, 1, 1, 0)
            gl.PopMatrix()
        end
    end
    gl.UseShader(0)
    gl.Texture(false)
    drawParticles(visible, 1)
    gl.DepthMask(false)

    gl.Blending(GL.SRC_ALPHA, GL.ONE)
    for _, p in ipairs(visible) do
        if p.age < flashLife then
            gl.PushMatrix()
            gl.Translate(p.x, p.y + 2.4, p.z)
            gl.Billboard()
            gl.BeginEnd(GL.TRIANGLE_FAN, flash, (1 - p.age / flashLife)^2)
            gl.PopMatrix()
        end
    end
    gl.Blending(false)
    gl.DepthTest(false)
    gl.DepthMask(false)
    gl.Color(1, 1, 1, 1)
end

return M
