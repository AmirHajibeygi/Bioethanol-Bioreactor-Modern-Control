clc 
clear 
close all
x0 = [0.6416, 12.8632, 49.3209, 6.1147, 25.0066, 25.0062, 1000]';
u0 = [50, 35, 1]';
y0 = [];
ix = [];
iu = [1;2;3];
iy = [];

[x,u,y,dx] = trim('S04',x0,u0,y0,ix,iu,iy);
[A,B,C,D]  = linmod('S04',x,u0);

sys = ss(A,B,C,D);
Gs  = tf(sys);



Gs0 = evalfr(Gs,0);
RGA = Gs0.*inv(Gs0');