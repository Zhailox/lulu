-- title:   Lulu
-- author:  Zhailox
-- desc:    A game made for my girlfriend for her birthday :3
-- script:  lua

-- ==========================================
-- CONSTANTES Y ESTADO
-- ==========================================
solids = {
    [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[16]=true,[21]=true,[32]=true,
    [37]=true,[48]=true,[53]=true,[55]=true,[56]=true,[59]=true,[60]=true,
    [64]=true,[69]=true,[71]=true,[72]=true,[78]=true,[79]=true,[80]=true,
    [81]=true,[82]=true,[83]=true,[84]=true,[85]=true,[94]=true,[95]=true,
    [96]=true,[97]=true,[98]=true,[99]=true,[100]=true,[101]=true,[110]=true,
    [111]=true,[112]=true,[113]=true,[114]=true,[115]=true,[116]=true,[117]=true,
    [126]=true,[127]=true,[128]=true,[129]=true,[130]=true,[131]=true,[132]=true,
    [133]=true,[135]=true,[136]=true,[137]=true,[138]=true,[144]=true,[145]=true,[146]=true,[147]=true,
    [148]=true,[149]=true,[151]=true,[152]=true,[153]=true,[154]=true,[156]=true,
    [157]=true,[158]=true,[159]=true,[160]=true,[161]=true,[162]=true,[163]=true,
    [164]=true,[165]=true,[166]=true,[167]=true,[170]=true,[171]=true,[176]=true,
    [177]=true,[178]=true,[179]=true,[180]=true,[181]=true,[182]=true,[183]=true,
    [186]=true,[187]=true,[198]=true,[199]=true,[200]=true,[201]=true,[202]=true,
    [203]=true,[214]=true,[215]=true,[216]=true,[217]=true,[218]=true,[236]=true,[237]=true,[252]=true,[253]=true,[219]=true
}

treasures = {
    { id=224, x=37, y=25, text={es="Aunque esta flor es hermosa, no se compara a tu belleza mi amor, te amo mi lulu...", en="Although this flower is beautiful, it doesn't compare to your beauty my love, I love you my Lulu..."} },
    { id=226, x=104, y=22, text={es="Esta pulsera representa un pequeno detalle que solo demuestra un poco de todo el amor que siento por ti, mi lulu...", en="This bracelet is a small detail that shows just a bit of all the love I feel for you, my Lulu..."} },
    { id=228, x=70, y=40, text={es="Una panoleta rosita para una personita muy bonita, que linda es mi lulu...", en="A little pink scarf for a very pretty little person, how cute is my Lulu..."} },
    { id=230, x=44, y=56, text={es="Unas medias bonitas que van con la mas bonita, por que eres mi bonita lulu...", en="Some pretty socks that go with the prettiest one, because you are my pretty Lulu..."} },
    { id=232, x=62, y=76, text={es="Este frasco contiene muchas estrellitas de colores, pero la estrellita mas hermosa de todo el universo es mi lulu...", en="This jar contains many colorful little stars, but the most beautiful little star in the universe is my Lulu..."} }
}

cam = { x=0, y=0 }
water_anim = 0; water_timer = 0; TILE_VACIO = 255 
game_started = false

current_lang = "es"

trans = { active=false, frames=30, cur_frame=0, tx=0, ty=0, sx=0, sy=0, px=0, py=0, psx=0, psy=0 }
dialog = { active=false, text="", char_timer=0, char_index=0, speed=2 }

-- ==========================================
-- SISTEMA DE ENTIDADES 
-- ==========================================
player = {
    x=56, y=56, speed=1, dir="frente", moving=false, anim_timer=0, anim_frame=1,
    sprites = {
        frente = { idle={256, 258}, walk={260, 262} }, atras = { idle={264, 266}, walk={268, 270} },
        izq = { idle={288, 290}, walk={292, 294} }, der = { idle={296, 298}, walk={300, 302} }
    }
}

mobs = {}

function spawn_mobs(coords, w, h, speed, sprites, dialogs, sound)
    for _, pos in ipairs(coords) do
        table.insert(mobs, {
            x = pos[1]*8, y = pos[2]*8, w = w, h = h, speed = speed, 
            dir = "der", state = "idle", action_timer = math.random(60, 200), 
            anim_timer = 0, anim_frame = 1, sprites = sprites, dialogs = dialogs, sound = sound
        })
    end
end

spawn_mobs({{48,22},{84,22},{116,36},{78,42},{64,44},{68,46},{32,60}}, 16, 16, 0.5, 
    {izq={idle={324,326},walk={332,334}}, der={idle={320,322},walk={328,330}}},
    {es={"Piu piu!", "Pio pio...", "*Te mira mal*"}, en={"Cheep cheep!", "Peep peep...", "*Stares at you*"}},
    {2,"G-7"})

spawn_mobs({{48,8},{56,26},{92,42},{46,38},{52,62},{84,64}}, 32, 16, 0.5, 
    {izq={idle={360,364},walk={392,396}}, der={idle={352,356},walk={384,388}}},
    {es={"Muuuu!", "Muuu...", "*Sigue masticando pasto*"}, en={"Moooo!", "Mooo...", "*Keeps chewing grass*"}},
    {3,"G-3"})

-- ==========================================
-- MOTOR DE TEXTO (EXTENDED PRINT CONDENSADO)
-- ==========================================
char_height=6
function get_spaces(t) local s={} for i=1,#t do if t:sub(i,i)==" " then table.insert(s,i) end end if t~='' then table.insert(s,#t+1) end return s end
function get_text_width(t,f,sc,sm,sh) local tw=print(t,10000,-10000,15,f,sc,sm) return sh and tw+sc or tw end
function split_newline(t) local s={} while t:match('\n') do local id=t:find('\n') table.insert(s,t:sub(1,id-1).." ") t=t:sub(id+1,#t) end table.insert(s,t) return s end
function split_text(t,wm,f,sc,sm,sh) local st,lw={},{} local snl=split_newline(t) for i=1,#snl do local l=snl[i] local s=get_spaces(l) while #s>0 do for j=#s,1,-1 do local sub=l:sub(1,s[j]-1) local w=get_text_width(sub,f,sc,sm,sh) if w<=wm or j==1 then table.insert(st,sub) table.insert(lw,w) l=l:sub(s[j]+1,#l) s=get_spaces(l) break end end end end return st,lw end
function too_wide(lw,mw) for i=1,#lw do if lw[i]>mw then return true end end return false end
function get_pos(p,a,s) local rp=0 if type(p)=='table' then if #p==0 then return nil elseif #p==1 then rp=p[1] elseif #p==2 then rp=(a==-1 and p[1]) or (a==0 and (p[1]+p[2])/2) or p[2] end else rp=p end return (a==-1 and rp) or (a==0 and rp-math.floor(s/2)) or rp-s end
function eprint(t,x,ax,y,ay,c,f,sc,sm,off,il,asm,sh) x=x or 0 ax=ax or -1 y=y or 0 ay=ay or -1 c=c or 15 sc=math.floor(sc or 1) il=il or sc if type(x)=='table' then if #x==0 then x={off,240-off} elseif #x==2 then x={x[1]+off,x[2]-off} end end if type(y)=='table' then if #y==0 then y={off,136-off} elseif #y==2 then y={y[1]+off,y[2]-off} end end local lw={} local lh=math.floor(char_height*sc)+(sh and sc or 0) if type(x)=='table' and #x==2 then local st st,lw=split_text(t,x[2]-x[1],f,sc,sm,sh) if not sm and asm and (too_wide(lw,x[2]-x[1]) or (type(y)=='table' and #y==2 and (#st*(lh+il)-il>y[2]-y[1]))) then sm=true st,lw=split_text(t,x[2]-x[1],f,sc,sm,sh) end t=st end if type(t)=="string" then local w=get_text_width(t,f,sc,sm,sh) x=get_pos(x,ax,w) y=get_pos(y,ay,lh) if sh then print(t,x-sc,y+sc,sh,f,sc,sm) end print(t,x,y,c,f,sc,sm) elseif type(t)=="table" then local yh=get_pos(y,ay,(lh+il)*#t-il) for i=1,#t do local xl=get_pos(x,ax,lw[i]) local yl=yh+(i-1)*(lh+il) if sh then print(t[i],xl,yl+sc,sh,f,sc,sm) print(t[i],xl+sc,yl,c,f,sc,sm) else print(t[i],xl,yl,c,f,sc,sm) end end end local tw=0 if #lw>0 then tw=math.max(table.unpack(lw)) end return tw, #lw*lh+(#lw-1)*il end

-- ==========================================
-- LOGICA 
-- ==========================================
function is_solid(x, y) return (x<0 or y<0) or solids[mget(math.floor(x/8), math.floor(y/8))] or false end
function can_move(x, y, w, h) return not (is_solid(x+2,y+h-6) or is_solid(x+w-3,y+h-6) or is_solid(x+2,y+h-1) or is_solid(x+w-3,y+h-1)) end

function interact()
    local cx, cy, ix, iy = player.x + 8, player.y + 8, player.x + 8, player.y + 8
    if player.dir=="frente" then iy=cy+12 elseif player.dir=="atras" then iy=cy-12 elseif player.dir=="izq" then ix=cx-12 else ix=cx+12 end

    for _, t in ipairs(treasures) do
        local tx, ty = t.x*8, t.y*8
        if ix >= tx and ix <= tx+16 and iy >= ty and iy <= ty+16 then
            dialog.active, dialog.text, dialog.char_index, dialog.char_timer = true, t.text[current_lang], 0, 0
            return
        end
    end

    for _, m in ipairs(mobs) do 
        if ix >= m.x and ix <= m.x+m.w and iy >= m.y and iy <= m.y+m.h then
            local d_list = m.dialogs[current_lang]
            dialog.active, dialog.text, dialog.char_index, dialog.char_timer = true, d_list[math.random(1,#d_list)], 0, 0
            return
        end
    end
end

function check_transition()
    local tx, ty = math.floor(player.x/240)*240, math.floor(player.y/136)*136
    if tx ~= cam.x or ty ~= cam.y then
        trans.active, trans.cur_frame = true, 0
        trans.tx, trans.ty = tx, ty
        trans.sx, trans.sy = (tx-cam.x)/trans.frames, (ty-cam.y)/trans.frames
        local target_px, target_py = player.x, player.y
        if tx > cam.x then target_px = tx + 1 
        elseif tx < cam.x then target_px = tx + 240 - 17 end 
        if ty > cam.y then target_py = ty + 1 
        elseif ty < cam.y then target_py = ty + 136 - 17 end 
        trans.px, trans.py = target_px, target_py
        trans.psx, trans.psy = (target_px - player.x) / trans.frames, (target_py - player.y) / trans.frames
    end
end

function update_transition()
    trans.cur_frame = trans.cur_frame + 1
    cam.x, cam.y, player.x, player.y = cam.x+trans.sx, cam.y+trans.sy, player.x+trans.psx, player.y+trans.psy
    player.anim_timer = player.anim_timer + 1
    if player.anim_timer > 10 then player.anim_timer, player.anim_frame = 0, player.anim_frame==1 and 2 or 1 end
    if trans.cur_frame >= trans.frames then
        cam.x, cam.y, player.x, player.y, trans.active = trans.tx, trans.ty, trans.px, trans.py, false
    end
end

function update_player()
    player.moving = false
    local dx, dy = 0, 0
    if btn(0) then dy=-1; player.dir="atras"; player.moving=true end
    if btn(1) then dy=1; player.dir="frente"; player.moving=true end
    if btn(2) then dx=-1; player.dir="izq"; player.moving=true end
    if btn(3) then dx=1; player.dir="der"; player.moving=true end
    local nx, ny = player.x+(dx*player.speed), player.y+(dy*player.speed)
    local is_trapped = not can_move(player.x, player.y, 16, 16)
    
    if is_trapped then
        player.x = nx
        player.y = ny
    else
        if can_move(nx, player.y, 16, 16) then player.x = nx end
        if can_move(player.x, ny, 16, 16) then player.y = ny end
    end
    player.anim_timer = player.anim_timer + 1
    if player.anim_timer > 40 then 
        player.anim_timer, player.anim_frame = 0, player.anim_frame==1 and 2 or 1
        if player.moving == true then sfx(0,"B-8",-1,3) end
    end
end

function update_animals()
    for _, m in ipairs(mobs) do
        m.action_timer = m.action_timer - 1
        talk = math.random(0,999)
        if talk == 0 and
        math.abs(m.x-player.x)<=30*8 and math.abs(m.y-player.y)<=20*8 
        then sfx(m.sound[1],m.sound[2],-1,3) end
        if m.action_timer <= 0 then
            m.state = m.state=="idle" and "walk" or "idle"
            m.action_timer = m.state=="walk" and math.random(120,180) or math.random(240,360)
            if m.state=="walk" then m.dir = math.random(1,2)==1 and "der" or "izq" end
        end
        if m.state=="walk" then
            local nx = m.x + (m.dir=="der" and m.speed or -m.speed)
            if can_move(nx, m.y, m.w, m.h) then m.x = nx else m.state, m.action_timer = "idle", 60 end
        end
        m.anim_timer = m.anim_timer + 1
        if m.anim_timer > 35 then m.anim_timer, m.anim_frame = 0, m.anim_frame==1 and 2 or 1 end
    end
end

-- ==========================================
-- SISTEMA DE DIBUJADO Y UI
-- ==========================================
function draw_9slice(x, y, cols, rows, scale)
    local sz = 8 * scale
    for r=0, rows-1 do
        for c=0, cols-1 do
            local id = 481
            if r==0 and c==0 then id=464 elseif r==0 and c==cols-1 then id=466 elseif r==rows-1 and c==0 then id=496 elseif r==rows-1 and c==cols-1 then id=498 elseif r==0 then id=465 elseif r==rows-1 then id=497 elseif c==0 then id=480 elseif c==cols-1 then id=482 end
            spr(id, x+c*sz, y+r*sz, 0, scale)
        end
    end
end

function draw_bg(t) return (t==46 or t==47 or t==62 or t==63) and TILE_VACIO or ((t>=102 and t<=103) or (t>=118 and t<=119)) and t+(water_anim*2) or t end
function draw_fg(t) return (t==46 or t==47 or t==62 or t==63) and t or TILE_VACIO end

function draw_entities()
    for _, m in ipairs(mobs) do if m.w == 32 then spr(m.sprites[m.dir][m.state][m.anim_frame], m.x-cam.x, m.y-cam.y, 0, 1, 0, 0, 4, 2) end end
    for _, m in ipairs(mobs) do if m.w == 16 then spr(m.sprites[m.dir][m.state][m.anim_frame], m.x-cam.x, m.y-cam.y, 0, 1, 0, 0, 2, 2) end end
    local p_anim = player.moving and player.sprites[player.dir].walk or player.sprites[player.dir].idle
    spr(p_anim[player.anim_frame], player.x-cam.x, player.y-cam.y, 0, 1, 0, 0, 2, 2)
end

function draw_dialog_box()
    if not dialog.active then return end
    local bw, bh = 12*16, 3*16
    local bx, by = (240-bw)/2, 136-bh-6
    draw_9slice(bx, by, 12, 3, 2)
    eprint(string.sub(dialog.text,1,dialog.char_index), {bx+14, bx+bw-14}, -1, by+10, -1, 4, false, 1, false, 0, 1, false, false)
    if dialog.char_index == 1 then
     if dialog.text == "Muuuu!" or dialog.text == "Muuu..." or dialog.text == "Moooo!" or dialog.text == "Mooo..." then sfx(3,"G-3",-1,2) end
     if dialog.text == "Piu piu!" or dialog.text == "Pio pio..." or dialog.text == "Cheep cheep!" or dialog.text == "Peep peep..." then sfx(2,"G-7",-1,2) end
    end
    if dialog.char_index < #dialog.text then
        dialog.char_timer = dialog.char_timer + 1
        if dialog.char_timer >= dialog.speed then 
         dialog.char_timer, dialog.char_index = 0, dialog.char_index + 1 
         sfx(1,"C-6",-1,3)
        end
    end
end

function draw_menu()
    spr(451, (240-64)/2, 20, 0, 1, 0, 0, 8, 4)
    local bx, by = (240-64)/2, 136-16-15
    draw_9slice(bx, by, 8, 2, 1)
    
    local play_text = current_lang == "es" and "Z: JUGAR" or "Z: PLAY"
    print(play_text, bx+10, by+5, 4, false, 1, false)
    
    local lang_text = current_lang == "es" and "X: INGLES" or "X: SPANISH"
    print(lang_text, 175, 5, 10, false, 1, false)
end

-- ==========================================
-- BUCLE PRINCIPAL
-- ==========================================
music(0)
function TIC()
    if not game_started then
        if btnp(4) then game_started = true end 
        if btnp(5) then 
            current_lang = current_lang == "es" and "en" or "es"
        end
    else
        if btnp(4) then
            if dialog.active then
                dialog.char_index = dialog.char_index >= #dialog.text and #dialog.text+1 or #dialog.text
                if dialog.char_index > #dialog.text then dialog.active = false end
            elseif not trans.active then interact() end
        end
        if not dialog.active and not trans.active then update_player(); check_transition()
        elseif trans.active then update_transition() end
    end

    update_animals()
    water_timer = water_timer + 1
    if water_timer > 15 then water_timer, water_anim = 0, (water_anim+1)%4 end

    cls(5) 
    map(math.floor(cam.x/8), math.floor(cam.y/8), 30, 17, 0, 0, 0, 1, draw_bg)
    for _, t in ipairs(treasures) do spr(t.id, t.x*8-cam.x, t.y*8-cam.y, 0, 1, 0, 0, 2, 2) end
    draw_entities()
    map(math.floor(cam.x/8), math.floor(cam.y/8), 30, 17, 0, 0, 0, 1, draw_fg)
    
    if not game_started then draw_menu() else draw_dialog_box() end
end