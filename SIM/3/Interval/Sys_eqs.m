function Dx=Sys_eqs(x,u)

%% states 
C_X = x(1);  %Biomass Concentration [g/L]
C_E = x(2);  %BioEthanol Concentration [g/L]
C_S = x(3);  %Substrate Concentration [g/L]
C_O2= x(4);  %Oxygen Concentration [g/L]
T_R = x(5);  %Bioreactor temperature [C]
T_j = x(6);  %Jacket output flow temperature [C]
V_R = x(7);  %Active bioreactor vol. [L]

%% Input Variable 
C_Sin = (1+ u(1)/100)*65;      %[g/L]
T_in  = (1+ u(2)/100)*32;      %[C]
F_in  = (1+ u(3)/100)*25;      %[L/h]
alpha = u(4);
T_jin = (1+ u(5)/100)*25;      %[C]
F_j   = (1+ u(6)/100)*25;      %[L/h]

Y_SX  = (1+ u(7)/100)*0.607;   %[g/g]
Y_SE  = (1+ u(8)/100)*0.435;   %[g/g]
K_La0 = (1+ u(9)/100)*38;      %[h^-1]
Y_O2  = (1+ u(10)/100)*0.970;  %[g/g]
C_hR  = (1+ u(11)/100)*4.180;  %[J/g/K]
rho_R = (1+ u(12)/100)*1080;   %[g/L]
K_E   = (1+ u(13)/100)*0.139;
K_E1  = (1+ u(14)/100)*0.070; 

%% Input amount at st. st. condition

% C_Sin = 65;    %[g/L]
% T_in  = 32;    %[C]
% F_in  = 25;    %[L/h]
% alpha = 1;
% T_jin = 25;    %[C]
% F_j   = 25;    %[L/h]

% Y_SX  = 0.607; %[g/g]
% Y_SE  = 0.435; %[g/g]
% K_La0 = 38;    %[h^-1]
% Y_O2  = 0.97;  %[g/g]
% C_hR  = 4.18;  %[J/g/K]
% rho_R = 1080;  %[g/L]
% K_E   = 0.139; 
% K_E1  = 0.07;


%% Constant Variable

pH = 7.5;

H_R = 2.0; %[m]
D_R = 1.0; %[m]

deltaH_r = -518*1000; %[J/mol O2]
U= 3600*1000;         %[J/h/m2/K]
A_t = 1;              %[m2]

rho_j = 1000; %[g/L]

V_Rss = 1000; %[L]
V_j = 50; %[L]


C_hj = 4.18; %[J/g/K]

K_La  = K_La0 * 1.024^(T_R - 20);

A_c = (3.14 / 4) * D_R^2;
h_ss = (V_Rss /1000) / A_c; %[m]
F_outss = 25; %[L/h]
C_v = (F_outss / 1000) / (h_ss^(3/2)); %[m^1.5/h] 


h = (V_R /1000) / A_c; %[m]
F_out = alpha * C_v * h^(3/2) * 1000; %[L/h]

%% Kinetic Rates
ru = [Y_O2, K_E, K_E1]';
r = KineticRates(x,ru,pH);

nu_X    = r(1);
nu_E    = r(2);
C_O2sat = r(3);
nu_O2   = r(4);
r_O2    = r(5);

%% Dynamic Equs.
Mw_O2 = 32; %[g/mol]

DVRCX  = nu_X * C_X * V_R - F_out * C_X;
DVRCE  = nu_E * C_X * V_R - F_out * C_E;
DVRCS  = -(nu_X/ Y_SX + nu_E/Y_SE) * C_X * V_R + F_in * C_Sin - F_out * C_S;
DVRCO2 = K_La * (C_O2sat - C_O2) * V_R - (nu_O2 / Y_O2) * C_X * V_R - F_out * C_O2;
DVRTR  = (F_in * (T_in + 273) - F_out * (T_R + 273) + ((-deltaH_r * r_O2) / Mw_O2) * V_R - A_t * U * (T_R - T_j)) / (rho_R * C_hR);
DTj    = F_j * ((T_jin - T_j) / V_j) + A_t * U * (T_R - T_j) / (V_j * rho_j * C_hj);
DVR    = F_in - F_out;

DC_X  = (DVRCX - DVR * C_X) / V_R;
DC_E  = (DVRCE - DVR * C_E) / V_R;
DC_S  = (DVRCS - DVR * C_S) / V_R;
DC_O2 = (DVRCO2 - DVR * C_O2) / V_R;
DT_R  = (DVRTR - DVR * (T_R + 273)) / V_R;
DT_j  = DTj;
DV_R  = DVR;

Dx=[DC_X, DC_E, DC_S, DC_O2, DT_R, DT_j, DV_R]';