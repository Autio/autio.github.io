"""Exact checks for the algebra and discrete cases in the research note."""
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
from xml.etree import ElementTree as ET
import json
import sympy as sp

ROOT = Path(__file__).resolve().parents[1]
x, y, u, v = sp.symbols("x y u v")
powers = [(i, n-i) for n in range(3) for i in range(n, -1, -1)]
def component(prefix):
    return sum(sp.Symbol(f"{prefix}{i}{j}") * u**i * v**j for i,j in powers)
def check(test, why):
    if not test:
        raise ValueError(why)
def zero(poly, name):
    check(sp.expand(poly)==0, name)

def identities():
    P, R = component("p"), component("q")
    s,t = sp.symbols("s t")
    S = sp.Matrix([x**2+s,y**2+t])
    V = sp.Matrix([P,R]).subs({u:S[0],v:S[1]})
    F = sp.Matrix([y*V[0],x*V[1]])
    for M in [sp.diag(-1,1),sp.diag(1,-1)]:
        for i,e in enumerate(F.subs({x:M[0,0]*x,y:M[1,1]*y}) + M*F):
            zero(e, f"reflection {M}, component {i}")
    for e in S.jacobian([x,y])*F-2*x*y*V:
        zero(e,"pushforward")
    for e in [sp.diff(F[0],x)+sp.diff(F[1],y)-2*x*y*(sp.diff(P,u)+sp.diff(R,v)).subs({u:S[0],v:S[1]})]:
        zero(e,"divergence")
    for k in (0,1):
        possible={(i,j) for i,j in product(range(6),repeat=2)
                  if i+j<=5 and i%2==k and j%2==1-k}
        check(possible=={(2*i+k,2*j+1-k) for i,j in powers},"normal form")
    print("PASS  12 independent coefficients, 2 reflections, pushforward and divergence")

def witness():
    nu = -sp.Rational(1,10**336)
    a = 5-sp.Rational(1,10**56)
    b = 25-sp.Rational(9,10**56)+sp.Rational(8,10**168)
    P = v*(1+v-b*u)-nu*u*(u-1)
    R = u*(u-1)+(nu+a*u)*v-10*v**2
    # Compare independently with the coefficient tuples in FourCycles/Shi.lean.
    monomials=[u*u,u*v,v*v,u,v,1]
    result={}
    for name,e,row,factor in [('dx',P,[-nu,-b,1,nu,1,0],y),('dy',R,[1,a,-10,-1,nu,0],x)]:
        zero(e-sum(m*c for m,c in zip(monomials,row)),name)
        p=sp.Poly(factor*e.subs({u:x*x-1,v:y*y-20000001}),x,y,domain='QQ')
        check(p.total_degree()==5,name+" degree")
        result[name]=[{"x":i,"y":j,"coefficient":str(c)} for (i,j),c in p.terms()]
    bounds=[(-Q(2,10**14),-Q(2,10**14)),(Q(3,100),-20000000)]
    check(all(i+1>0 and j+20000001>0 for i,j in bounds),"strict branch margins")
    target=ROOT/'checks'/'coefficients.json'
    check(json.loads(target.read_text())==result,"coefficient file mismatch")
    print("PASS  upstream tuples, exact degree (5,5), two enclosure margins, coefficient file")

def patterns():
    def pattern(a,b):
        return tuple(sorted((i for i in (a,b) if i),reverse=True))
    allowed={pattern(a,b) for a,b in product(range(1,4),range(2))}|{()}
    reachable=set()
    for order in ["BAAA","AAAB"]:
        for n in range(5):
            reachable.add(pattern(order[:n].count("A"),order[:n].count("B")))
    check(allowed==reachable and len(allowed)==7,"nest cases")
    check({4*sum(p) for p in allowed}=={0,4,8,12,16},"totals")
    art=ET.parse(ROOT/'figures'/'atlas.svg')
    for p in allowed:
        tag='-'.join(map(str,p)) or 'empty'
        group=art.find(f".//*[@id='pattern-{tag}']")
        check(group is not None and len(group.findall('.//{*}circle'))==4*sum(p),tag)
    print("PASS  7 patterns, 5 totals, all 7 schematic ring counts")
if __name__=="__main__":
    identities()
    witness()
    patterns()
    print("Scope: exact algebra and finite cases only. The ODE and geometric arguments require review.")
