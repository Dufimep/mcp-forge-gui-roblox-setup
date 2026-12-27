#!/usr/bin/env python3
"""Which G puts a blade where it should point: aim.py "R W RA RE" x,y,z   (each joint as x,y,z; the direction: right, up, back)
e.g. aim.py "-8,0,0 -14,24,0 46,60,0 70,0,0" -0.35,-0.25,0.9"""
import sys,numpy as np
from math import *
def e(x,y,z):
    x,y,z=map(radians,(x,y,z));X=np.array([[1,0,0],[0,cos(x),-sin(x)],[0,sin(x),cos(x)]]);Y=np.array([[cos(y),0,sin(y)],[0,1,0],[-sin(y),0,cos(y)]]);Z=np.array([[cos(z),-sin(z),0],[sin(z),cos(z),0],[0,0,1]]);return Y@X@Z
def aim(js,d):
    M=np.eye(3)
    for j in js:M=M@e(*j)
    d=np.array(d,float);d/=np.linalg.norm(d);q=M.T@d;x=degrees(asin(max(-1,min(1,q[1]))));y=degrees(atan2(-q[0],-q[2]));return [(round(x),round(y)),(round(180-x),round((y+360)%360-180)),(round(-180-x),round((y+360)%360-180))]
if __name__=='__main__':print(aim([tuple(map(float,j.split(','))) for j in sys.argv[1].split()],tuple(map(float,sys.argv[2].split(',')))))
