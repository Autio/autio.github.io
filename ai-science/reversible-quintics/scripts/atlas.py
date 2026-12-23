"""Generate topological schematics. No numerical trajectories are plotted."""
from pathlib import Path
from html import escape
ROOT=Path(__file__).resolve().parents[1]
def diagram(pattern,X,Y,s=1):
    label='-'.join(map(str,pattern)) or 'empty'
    out=[f'<g id="pattern-{label}" transform="translate({X} {Y}) scale({s})">',
         '<path d="M-91,0 H91 M0,-91 V91" stroke="#92a8b7" fill="none" stroke-dasharray="3 3"/>']
    for i in [-1,1]:
        for j in [-1,1]:
            for n,k in enumerate(pattern):
                cx,cy,color=(39,43,"#007c76") if not n else (75,72,"#c14b25")
                if len(pattern)==1: cx,cy=47,47
                for r in range(k):
                    out.append(f'<circle cx="{i*cx}" cy="{j*cy}" r="{(10+9*r) if not n else 9}" fill="none" stroke="{color}" stroke-width="2.4"/>')
    return ''.join(out)+'</g>'
def text(x,y,t,size,fill='#163a50',weight=400,anchor='middle'):
    return f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="Arial,sans-serif" font-weight="{weight}" font-size="{size}" fill="{fill}">{escape(t)}</text>'
out=['<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="590" viewBox="0 0 1000 590" role="img" aria-labelledby="title desc"><title id="title">Seven possible nesting patterns</title><desc id="desc">Four mirror quadrants repeat each pattern. Three nested cycles and a separate one per quadrant give sixteen.</desc><rect width="1000" height="590" fill="#f3f8fa"/>']
out += [text(35,59,"QUINTIC FIELDS",15,'#007c76',700,'start'),text(35,101,"Seven ways",27,weight=700,anchor='start'),text(35,134,"to nest",27,weight=700,anchor='start'),text(35,189,"Dashed lines mark",16,anchor='start'),text(35,212,"the reversing axes.",16,anchor='start')]
for idx,p in enumerate([(),(1,),(2,),(1,1),(3,),(2,1),(3,1)],1):
    X,Y=125+250*(idx%4),126+268*(idx//4)
    out.extend([diagram(p,X,Y,1.04),text(X,Y+127,f"{sum(p)*4} cycles",19,weight=700),text(X,Y+149,(' + '.join(map(str,p))+' per quadrant') if p else 'empty',15,'#446478')])
out += [text(35,573,"Schematic only. The circles indicate nesting, not the shapes of the periodic orbits.",15,'#46687b',400,'start'),'</svg>']
(ROOT/'figures'/'atlas.svg').write_text('\n'.join(out)+'\n')
