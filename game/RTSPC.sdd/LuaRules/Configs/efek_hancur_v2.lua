-- Serpihan dan cangkang kejut efek hancur v2 (✅ user 2026-12-01: "integrasikan ke game tanpa menguraangi grafis
-- ledakan, harus sama ama di blender"). Demo: blender-assets/fraksi-1/efek/ledakan-hancur-v2 (hancur_demo.py,
-- profil-hancur.json).
--
-- Serpihan tanpa state: tiap keping = satu instans, nilai acaknya dari hash gl_InstanceID, posisinya fungsi waktu
-- dengan rumus geometry nodes demo:
--     pos = awal + v * (1 - e^-kt) / k - g t^2 / 2, dibatasi permukaan tanah (heightmap)
-- Jumlah keping, laju, ukuran, umur, pijar, dan warna sama dengan demo (satuan meter, 1 m = 8 elmo).
local sp = Spring
local M = {}
local elmo = 8
local daftar = {}
local shader, cangkangShader, vao, vbo, bola
local loc = {}
local cangkang = {}

-- Urutan dan angka sama dengan serpihan() di hancur_demo.py. x = 2 untuk bangunan, u = 1,6 (ukuran keping bangunan).
local function jenis(x, u, bangunan)
    local j = {
        {nama = "bara", n = 2200 * x, vmin = 8, vmax = 30 * x^.4, ukuran = {.01 * u, .022 * u}, zmin = -.1, k = 1.3,
            hidup = {.5, 1.7}, sebar = .35, angkat = .4, garis = true, warna = 0},
        {nama = "logam", n = 1400 * x, vmin = 4, vmax = 22 * x^.4, ukuran = {.05 * u, .22 * u}, zmin = 0, k = .7,
            panas = .8, sebar = .4, angkat = .35, aspek = {1, .6, .25}, putar = 14, cat = {.05, .05, .045, 9}},
        {nama = "tanah", n = 700 * x, vmin = 2, vmax = 9 * x^.4, ukuran = {.06 * u, .2 * u}, zmin = .5, k = .9,
            sebar = .5, angkatM = .1, aspek = {1, .8, .6}, putar = 8, cat = {.07, .05, .03, 0}},
        {nama = "bongkah", n = 28 * x, vmin = 5, vmax = 13, ukuran = {.25, bangunan and 1.0 or .6}, zmin = .35,
            k = .35, panas = 2.5, sebar = .3, angkat = .4, aspek = {1, .6, .25}, putar = 6, cat = {.06, .065, .05, 6}},
    }
    if bangunan then
        j[#j + 1] = {nama = "beton", n = 900, vmin = 3, vmax = 15, ukuran = {.08, .35}, zmin = .3, k = .6,
            sebar = .5, angkat = .4, aspek = {1, .8, .5}, putar = 9, cat = {.16, .155, .14, 2}}
    end
    return j
end

-- Peluru artileri kena unit (✅ user 2026-12-01: "buat effect peluru artileri hit ke unit, gua pengen ratusan percikan
-- api menyala menyebar" lalu "lanjut integrasi dan uji di game"). Angka sama dengan hit() di
-- blender-assets/fraksi-1/efek/artileri-hit-unit/hit_unit_demo.py. Arah condong: pantul = arah pantulan peluru dari
-- pelat, n = normal pelat (vektor ruang demo: x, y, z ke atas).
local function jenisHit(pantul, n)
    local function c(a, ka, b, kb)
        return {a[1] * ka + b[1] * kb, a[2] * ka + b[2] * kb, a[3] * ka + b[3] * kb}
    end
    local bias = c(pantul, .45, n, .35)
    return {
        {nama = "percikan", n = 650, vmin = 6, vmax = 34, ukuran = {.008, .018}, zmin = -1, k = 1.6,
            hidup = {.35, 1.4}, sebar = .12, angkat = 0, garis = true, minPiksel = true, bias = bias, tunda = .06, warna = 5},
        {nama = "pantulan", n = 180, vmin = 15, vmax = 45, ukuran = {.006, .012}, zmin = -1, k = 2.2,
            hidup = {.15, .5}, sebar = .08, angkat = 0, garis = true, minPiksel = true, bias = c(pantul, 1.8, n, 0), warna = 5},
        {nama = "lelehan", n = 45, vmin = 2, vmax = 8, ukuran = {.025, .06}, zmin = -.2, k = .5, panas = 1.8,
            sebar = .15, angkat = 0, aspek = {1, 1, .8}, putar = 4, bias = c(n, .6, n, 0), cat = {.05, .045, .04, 30}},
        {nama = "pecahan", n = 60, vmin = 3, vmax = 14, ukuran = {.02, .07}, zmin = -.5, k = .8, panas = .6,
            sebar = .12, angkat = 0, aspek = {1, .6, .25}, putar = 14, bias = c(bias, .6, n, 0),
            cat = {.07, .078, .062, 6}},
    }
end

local vertex = [[
layout(location = 0) in vec3 vertex;
uniform vec4 asal;       // xyz elmo, waktu lahir (detik)
uniform vec4 gerak;      // vmin, vmax (m/dtk), zmin arah, k hambatan
uniform vec4 bentuk;     // ukuran min, max (m), umur min, max (max <= 0: tidak hilang)
uniform vec4 lain;       // umur pijar (0: tanpa), sebar (m), angkat (m), putar (rad/m)
uniform vec4 aspekGaris; // aspek xyz, garis (1: memanjang searah gerak, 2: + lebar minimal 1 piksel)
uniform vec4 jam;        // waktu sekarang, elmo per meter, seed, mulai pudar (detik)
uniform vec4 condong;    // bias arah xyz (ruang demo), jeda lahir maks (detik)
uniform vec2 peta;
uniform float layar;     // tinggi viewport (piksel)
uniform sampler2D tinggi;
out vec3 dunia;
out float panas;
out float cakup;

uint campur(uint x) {
    x ^= x >> 16; x *= 0x7feb352du; x ^= x >> 15; x *= 0x846ca68bu; x ^= x >> 16;
    return x;
}
float acak(int j) {
    return float(campur(uint(gl_InstanceID) * 97u + uint(j) * 7919u + uint(jam.z))) / 4294967295.0;
}
float rentang(float a, float b, int j) { return mix(a, b, acak(j)); }
mat3 euler(vec3 r) {
    float cx = cos(r.x), sx = sin(r.x), cy = cos(r.y), sy = sin(r.y), cz = cos(r.z), sz = sin(r.z);
    mat3 X = mat3(1, 0, 0, 0, cx, sx, 0, -sx, cx);
    mat3 Y = mat3(cy, 0, -sy, 0, 1, 0, sy, 0, cy);
    mat3 Z = mat3(cz, sz, 0, -sz, cz, 0, 0, 0, 1);
    return Z * Y * X;
}

void main() {
    const float G = 9.8;
    // Ruang demo Blender: x, y, z ke atas (meter).
    vec3 arah = normalize(vec3(rentang(-1.0, 1.0, 0), rentang(-1.0, 1.0, 1), rentang(gerak.z, 1.0, 2)) + vec3(0, 0, 1e-4));
    arah = normalize(arah + condong.xyz + vec3(1e-4, 0, 0)); // demo: normalize(acak + bias)
    vec3 v = arah * (gerak.x + (gerak.y - gerak.x) * pow(acak(3), 1.8));
    float traw = jam.x - asal.w - acak(4) * condong.w;
    float t = max(traw, 0.0);
    float e = exp(-gerak.w * t);
    float f = (1.0 - e) / gerak.w;
    vec3 awal = vec3(0, 0, lain.z) + vec3(rentang(-1.0, 1.0, 5), rentang(-1.0, 1.0, 6), rentang(-.4, 1.0, 7)) * lain.y;
    vec3 pm = awal + v * f + vec3(0, 0, -.5 * G * t * t);
    float s = rentang(bentuk.x, bentuk.y, 8);
    float masker = traw > 0.0 ? 1.0 : 0.0;
    float h = 0.0;
    if (bentuk.w > 0.0) {
        float umur = rentang(bentuk.z, bentuk.w, 9);
        float sisa = max(0.0, 1.0 - t / umur);
        masker *= t < umur ? 1.0 : 0.0;
        s *= .35 + .65 * sisa;
        h = sisa;
    } else if (lain.x > 0.0) {
        h = max(0.0, 1.0 - t / rentang(lain.x * .5, lain.x * 1.5, 10));
    }
    masker *= clamp(1.0 - (t - jam.w) / 2.0, 0.0, 1.0);
    if (masker <= 0.0) {
        gl_Position = vec4(0.0, 0.0, 2.0, 1.0);
        return;
    }
    vec3 w = asal.xyz + vec3(pm.x, pm.z, pm.y) * jam.y;
    float dasar = texture(tinggi, (w.xz + 4.0) / (peta + 8.0)).r;
    w.y = max(w.y, dasar + .03 * jam.y);
    cakup = 1.0;
    if (aspekGaris.w > 1.5) {
        // Percikan setipis 1-2 cm jadi sub-piksel dari kamera RTS dan hilang; Blender menampilkannya lewat AA. Lebar
        // minimal 1,2 piksel, terangnya dikali cakupan (lebar asli / lebar tampil) supaya energinya sama.
        float piksel = distance(cameraViewInv[3].xyz, w) * 2.0 / (cameraProj[1][1] * layar) / jam.y;
        float sMin = .6 * piksel;
        if (s < sMin) { cakup = s / sMin; s = sMin; }
    }
    vec3 lokal;
    if (aspekGaris.w > .5) {
        vec3 vel = v * e + vec3(0, 0, -G * t);
        float panjang = max(length(vel) * .03, .08);
        vec3 za = normalize(vel + vec3(0, 0, 1e-5));
        vec3 xa = normalize(cross(abs(za.z) < .99 ? vec3(0, 0, 1) : vec3(1, 0, 0), za));
        vec3 ya = cross(za, xa);
        vec3 q = vertex * vec3(s, s, panjang);
        lokal = xa * q.x + ya * q.y + za * q.z;
    } else {
        vec3 r0 = vec3(rentang(0.0, 6.2832, 11), rentang(0.0, 6.2832, 12), rentang(0.0, 6.2832, 13));
        vec3 putar = vec3(rentang(-lain.w, lain.w, 14), rentang(-lain.w, lain.w, 15), rentang(-lain.w, lain.w, 16));
        lokal = euler(r0 + putar * f) * (vertex * aspekGaris.xyz * s);
    }
    w += vec3(lokal.x, lokal.z, lokal.y) * jam.y * masker;
    dunia = w;
    panas = h;
    gl_Position = cameraViewProj * vec4(w, 1.0);
}
]]

-- Warna demo (linear) -> layar: tone map 1 - e^-x lalu gamma 2,2, supaya pijar terang tetap jenuh seperti AgX.
local fragment = [[#version 430 core
in vec3 dunia;
in float panas;
in float cakup;
uniform int warna;       // 0 bara, 5 percikan pijar, 1 logam/tanah/puing (warna dari cat)
uniform vec4 cat;        // warna dasar linear, kuat pijar
uniform vec3 matahari, sinar, sekitar;
out vec4 fragColor;
vec3 ramp3(float h, vec3 a, vec3 b, vec3 c, float m) {
    return h < m ? mix(a, b, h / m) : mix(b, c, (h - m) / (1.0 - m));
}
void main() {
    vec3 n = normalize(cross(dFdx(dunia), dFdy(dunia)));
    float dif = abs(dot(n, matahari));
    vec3 col;
    if (warna == 0) {
        col = ramp3(panas, vec3(.5, .03, .003), vec3(1, .22, .02), vec3(1, .62, .25), .45) * (panas * 14.0 + .6);
    } else if (warna == 5) {
        // mat_percikan demo hit unit: merah -> oranye -> kuning -> putih-kuning, kuat 40 panas^1,3 + 0,8.
        vec3 a = panas < .35 ? mix(vec3(.45, .02, .002), vec3(1, .18, .015), panas / .35)
            : panas < .7 ? mix(vec3(1, .18, .015), vec3(1, .5, .1), (panas - .35) / .35)
            : mix(vec3(1, .5, .1), vec3(1, .85, .55), (panas - .7) / .3);
        col = a * (40.0 * pow(panas, 1.3) + .8) * cakup;
    } else {
        vec3 emis = ramp3(panas, vec3(.35, .015, .002), vec3(.9, .14, .01), vec3(1, .45, .08), .6) * pow(panas, 1.5) * cat.w;
        col = cat.rgb * (sekitar + sinar * dif) * 1.6 + emis;
    }
    fragColor = vec4(pow(1.0 - exp(-col), vec3(1.0 / 2.2)), 1.0);
}
]]

-- Cangkang kejut: kulit bola, terang di tepi siluet (fresnel pangkat 6), bening di tengah. Aditif.
local cangkangDef = {
    vertex = [[
        varying vec3 normal, view;
        void main() {
            vec4 eye = gl_ModelViewMatrix * gl_Vertex;
            view = -eye.xyz;
            normal = gl_NormalMatrix * gl_Normal;
            gl_Position = gl_ProjectionMatrix * eye;
        }
    ]],
    fragment = [[
        varying vec3 normal, view;
        uniform float dens;
        void main() {
            float facing = 1.0 - abs(dot(normalize(normal), normalize(view)));
            float fac = min(1.0, pow(facing, 6.0) * dens);
            vec3 col = pow(1.0 - exp(-vec3(1.0, .78, .5) * 2.5), vec3(1.0 / 2.2));
            gl_FragColor = vec4(col, fac);
        }
    ]],
}

local function buatBola()
    local function titik(lat, lon)
        local a, b = (lat / 16 - .5) * math.pi, lon / 32 * math.pi * 2
        local x, y, z = math.cos(a) * math.cos(b), math.sin(a), math.cos(a) * math.sin(b)
        gl.Normal(x, y, z)
        gl.Vertex(x, y, z)
    end
    for i = 0, 15 do
        for j = 0, 31 do
            titik(i, j); titik(i + 1, j); titik(i + 1, j + 1)
            titik(i, j); titik(i + 1, j + 1); titik(i, j + 1)
        end
    end
end

function M.Initialize()
    if not gl.CreateShader then return end
    cangkangShader = gl.CreateShader(cangkangDef)
    if cangkangShader then
        loc.dens = gl.GetUniformLocation(cangkangShader, "dens")
        bola = gl.CreateList(function() gl.BeginEnd(GL.TRIANGLES, buatBola) end)
    else
        sp.Echo("Destruction FX shell: " .. tostring(gl.GetShaderLog()))
    end
    if not gl.GetVBO or not gl.GetVAO or not gl.GetEngineUniformBufferDef then return end
    local matrices = gl.GetEngineUniformBufferDef(0)
    if not matrices then return end
    shader = gl.CreateShader({vertex = "#version 430 core\n" .. matrices .. vertex, fragment = fragment,
        uniformInt = {tinggi = 0}})
    if not shader then
        sp.Echo("Destruction FX debris: " .. tostring(gl.GetShaderLog()))
        return
    end
    for _, n in ipairs({"asal", "gerak", "bentuk", "lain", "aspekGaris", "jam", "condong", "peta", "layar", "warna", "cat",
            "matahari", "sinar", "sekitar"}) do
        loc[n] = gl.GetUniformLocation(shader, n)
    end
    -- Oktahedron (pengganti ico sphere subdiv 1 di demo), 8 segitiga.
    local p = {{1, 0, 0}, {-1, 0, 0}, {0, 1, 0}, {0, -1, 0}, {0, 0, 1}, {0, 0, -1}}
    local f = {{1, 3, 5}, {3, 2, 5}, {2, 4, 5}, {4, 1, 5}, {3, 1, 6}, {2, 3, 6}, {4, 2, 6}, {1, 4, 6}}
    local data = {}
    for _, tri in ipairs(f) do
        for _, i in ipairs(tri) do
            for a = 1, 3 do data[#data + 1] = p[i][a] end
        end
    end
    vbo = gl.GetVBO(GL.ARRAY_BUFFER, false)
    local batch = gl.GetVAO()
    if not vbo or not batch then return end
    vbo:Define(24, {{id = 0, name = "vertex", size = 3}})
    vbo:Upload(data)
    batch:AttachVertexBuffer(vbo)
    vao = batch
end

function M.Shutdown()
    if vao then vao:Delete() end
    if vbo then vbo:Delete() end
    if shader then gl.DeleteShader(shader) end
    if cangkangShader then gl.DeleteShader(cangkangShader) end
    if bola then gl.DeleteList(bola) end
end

-- Satu kejadian = beberapa sistem serpihan (satu draw call per sistem). Rm: pengali sebar/angkat (meter).
local function tambah(t, x, y, z, Rm, daftarJenis, laju, banyak, seed, umur, pudar)
    local sistem = {}
    for _, j in ipairs(daftarJenis) do
        sistem[#sistem + 1] = {
            n = math.max(1, math.floor(j.n * banyak + .5)),
            gerak = {j.vmin * laju, j.vmax * laju, j.zmin, j.k},
            bentuk = {j.ukuran[1], j.ukuran[2], j.hidup and j.hidup[1] or 0, j.hidup and j.hidup[2] or 0},
            lain = {j.panas or 0, j.sebar * Rm, j.angkatM or j.angkat * Rm, j.putar or 0},
            aspek = j.aspek or {1, 1, 1}, garis = j.garis and (j.minPiksel and 2 or 1) or 0, warna = j.warna or 1,
            cat = j.cat or {0, 0, 0, 0}, condong = {j.bias and j.bias[1] or 0, j.bias and j.bias[2] or 0,
                j.bias and j.bias[3] or 0, j.tunda or .04},
            seed = (seed + #sistem * 104729) % 16777216,
        }
    end
    -- Batas 96 kejadian (kematian + artileri kena unit); yang tertua dibuang.
    if #daftar >= 96 then table.remove(daftar, 1) end
    daftar[#daftar + 1] = {t = t, x = x, y = y, z = z, R = Rm * elmo, sistem = sistem, umur = umur, pudar = pudar}
end

-- Rm: radius api (meter). k: skala unit (Medium Tank = 1). ukuran: lebar tapak bangunan (meter).
function M.Add(t, x, y, z, Rm, bangunan, k, ukuran, seed)
    if not vao then return end
    local x2, u, laju, banyak = 1, 1, 1, 1
    if bangunan then
        local f = math.max(.5, math.min(1.3, (ukuran or 16) / 16)) -- demo: Vehicle Factory 16 m
        x2, u, laju, banyak = 2, 1.6 * math.sqrt(f), math.sqrt(f), f
    else
        local s = math.max(.3, math.min(1.6, k or 1)) -- demo: Medium Tank (skala 1)
        laju, banyak, u = math.sqrt(s), math.max(.35, math.min(1, s)), math.sqrt(s)
    end
    tambah(t, x, y, z, Rm, jenis(x2, u, bangunan), laju, banyak, seed, bangunan and 14 or 10, bangunan and 12 or 8)
end

-- Peluru artileri kena unit. nx..: normal pelat, px..: arah pantulan peluru (ruang dunia Recoil, y ke atas).
function M.Hit(t, x, y, z, nx, ny, nz, px, py, pz, seed)
    if not vao then return end
    -- Dunia Recoil (x, y atas, z) -> ruang demo (x, z, y atas), sama dengan pemetaan posisi di shader.
    tambah(t, x, y, z, 1, jenisHit({px, pz, py}, {nx, nz, ny}), 1, 1, seed, 5, 3.5)
end

function M.Cangkang(t, x, y, z, R)
    if #cangkang >= 64 then table.remove(cangkang, 1) end
    cangkang[#cangkang + 1] = {t = t, x = x, y = y, z = z, R = R}
end

local function sekarang()
    return (sp.GetGameFrame() + (sp.GetFrameTimeOffset() or 0)) / Game.gameSpeed
end

-- Serpihan padat (tulis kedalaman). Dipanggil sebelum asap dan api transparan.
function M.DrawOpaque()
    if not vao or #daftar == 0 then return end
    local now = sekarang()
    local tampil = {}
    for i = #daftar, 1, -1 do
        local d = daftar[i]
        if now - d.t > d.umur then
            table.remove(daftar, i)
        elseif sp.IsSphereInView(d.x, d.y, d.z, d.R * 6 + 240) then
            tampil[#tampil + 1] = d
        end
    end
    if #tampil == 0 then return end
    gl.DepthTest(true)
    gl.DepthMask(true)
    gl.Blending(false)
    gl.Culling(false)
    gl.UseShader(shader)
    gl.Texture(0, "$heightmap")
    local sx, sy, sz = gl.GetSun("pos")
    local dr, dg, db = gl.GetSun("diffuse", "unit")
    local ar, ag, ab = gl.GetSun("ambient", "unit")
    gl.Uniform(loc.matahari, sx, sy, sz)
    gl.Uniform(loc.sinar, dr, dg, db)
    gl.Uniform(loc.sekitar, ar, ag, ab)
    gl.Uniform(loc.peta, Game.mapSizeX, Game.mapSizeZ)
    local _, tinggiLayar = gl.GetViewSizes()
    gl.Uniform(loc.layar, tinggiLayar)
    for _, d in ipairs(tampil) do
        gl.Uniform(loc.asal, d.x, d.y, d.z, d.t)
        for _, s in ipairs(d.sistem) do
            gl.Uniform(loc.gerak, s.gerak[1], s.gerak[2], s.gerak[3], s.gerak[4])
            gl.Uniform(loc.bentuk, s.bentuk[1], s.bentuk[2], s.bentuk[3], s.bentuk[4])
            gl.Uniform(loc.lain, s.lain[1], s.lain[2], s.lain[3], s.lain[4])
            gl.Uniform(loc.aspekGaris, s.aspek[1], s.aspek[2], s.aspek[3], s.garis)
            gl.Uniform(loc.jam, now, elmo, s.seed, d.pudar)
            gl.Uniform(loc.condong, s.condong[1], s.condong[2], s.condong[3], s.condong[4])
            gl.Uniform(loc.cat, s.cat[1], s.cat[2], s.cat[3], s.cat[4])
            gl.UniformInt(loc.warna, s.warna)
            vao:DrawArrays(GL.TRIANGLES, 24, 0, s.n)
        end
    end
    gl.Texture(0, false)
    gl.UseShader(0)
end

-- Cangkang kejut aditif: melebar 0,4R -> 2,5R dalam 0,22 detik, dens (1 - u)^2.
function M.DrawShell()
    if not cangkangShader or not bola or #cangkang == 0 then return end
    local now = sekarang()
    gl.DepthTest(true)
    gl.DepthMask(false)
    gl.Blending(GL.SRC_ALPHA, GL.ONE)
    gl.Culling(GL.BACK)
    gl.UseShader(cangkangShader)
    for i = #cangkang, 1, -1 do
        local c = cangkang[i]
        local u = (now - c.t) / .22
        if u >= 1 then
            table.remove(cangkang, i)
        elseif u >= 0 and sp.IsSphereInView(c.x, c.y, c.z, c.R * 2.5) then
            local r = c.R * (.4 + 2.1 * (1 - (1 - u)^3))
            gl.Uniform(loc.dens, (1 - u)^2)
            gl.PushMatrix()
            gl.Translate(c.x, c.y, c.z)
            gl.Scale(r, r, r)
            gl.CallList(bola)
            gl.PopMatrix()
        end
    end
    gl.UseShader(0)
    gl.Culling(false)
    gl.Blending(GL.SRC_ALPHA, GL.ONE_MINUS_SRC_ALPHA)
    gl.DepthMask(true)
end

return M
