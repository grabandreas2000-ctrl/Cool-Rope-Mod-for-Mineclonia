function cool_rope.particles(pos, texture, amount)
 core.add_particlespawner({amount=amount or 8,time=0.35,minpos=pos,maxpos=pos,minvel={x=-1,y=0,z=-1},maxvel={x=1,y=2,z=1},minacc={x=0,y=-1,z=0},maxacc={x=0,y=0,z=0},minexptime=0.3,maxexptime=0.8,minsize=1,maxsize=2,texture=texture or "cool_rope_white.png",glow=6})
end
function cool_rope.draw_web_line(a,b)
 local dist = vector.distance(a,b)
 local count = math.max(2, math.min(12, math.ceil(dist * 0.45)))
 for i=0,count do
  local p = vector.add(a, vector.multiply(vector.subtract(b,a), i/count))
  core.add_particle({pos=p, velocity={x=0,y=0,z=0}, acceleration={x=0,y=0,z=0}, expirationtime=0.12, size=1.5, texture="cool_rope_white.png", glow=3})
 end
end
