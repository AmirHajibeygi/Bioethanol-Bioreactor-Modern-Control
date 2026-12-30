function r=KineticRates(x,ru,pH)

%% states 
C_X = x(1);  %Biomass Concentration [g/L]
C_E = x(2);  %BioEthanol Concentration [g/L]
C_S = x(3);  %Substrate Concentration [g/L]
C_O2= x(4);  %Oxygen Concentration [g/L]
T_R = x(5);  %Bioreactor temperature [C]
T_j = x(6);  %Jacket output flow temperature [C]
V_R = x(7);  %Active bioreactor vol. [L]

%% Reaction Input Variable 
Y_O2  = ru(1);
K_E   = ru(2); 
K_E1  = ru(3);


%% Kinetic Rates

%Biomass
A_1  = 9.5 * 10^8;      %[h^-1]
A_2  = 2.55 * 10^(0.3); %[h^-1]
E_a1 = 55*1000;         %[J/mol]
E_a2 = 22*1000;         %[J/mol]
K_S  = 1.03;            %[g/L]
R    = 8.31;            %[J/mol/K]

mus_X = A_1 * exp(-E_a1 / (R * (T_R + 273))) - A_2 * exp(-E_a2 / (R * (T_R + 273)));  %[h^-1]
nu_X  = mus_X * (C_S / (K_S + C_S)) * exp(-K_E * C_E);

%Bioethanol

K_S1  = 1.68;  %[g/L]
mus_E = 1.79;  %[h^-1]
nu_E  = mus_E * (C_S / (K_S1 + C_S)) * exp(-K_E1 * C_E);

%Saturatin Oxygen

m_NaCl  = 500; %[g]
m_CaCO3 = 100; %[g]
m_MgCl2 = 100; %[g]

Mw_Na    = 23;   %[g/mol]
Mw_Cl    = 35.5; %[g/mol]
Mw_Ca    = 40;   %[g/mol]
Mw_CO3   = 60;   %[g/mol]
Mw_Mg    = 24;   %[g/mol]
Mw_NaCl  = 58.5; %[g/mol]
Mw_CaCO3 = 100;  %[g/mol]
Mw_MgCl2 = 95.2; %[g/mol]

H_OH  =  0.941;
H_CO3 =  0.485;
H_Mg  = -0.314;
H_Na  = -0.550;
H_H   = -0.774;
H_Cl  =  0.844;
H_Ca  = -0.303;


SHJ_k = 0.5 * H_Na * (m_NaCl / Mw_NaCl) * (Mw_Na / V_R) ...
      + 2.0 * H_Ca * (m_CaCO3 / Mw_CaCO3) * (Mw_Ca / V_R) ...
      + 2.0 * H_Mg * (m_MgCl2 / Mw_MgCl2) * (Mw_Mg / V_R) ...
      + 0.5 * H_Cl * (m_NaCl / Mw_NaCl + 2.0 * m_MgCl2 / Mw_MgCl2) * (Mw_Cl / V_R) ...
      + 2.0 * H_CO3 * (m_CaCO3 / Mw_CaCO3) * (Mw_CO3 / V_R) ...
      + 0.5 * H_H * 10^(-pH) ...
      + 0.5 * H_OH *10^(pH-14);

C_O2sat = (14.16 - 0.394 * T_R + 0.00772 * T_R^2 - 0.000064* T_R^3) * 10^(-SHJ_k);

%Oxygen
K_O2   = 8.886;  %[g/L] 
mus_O2 = 0.5;    %[h^-1]
nu_O2  = mus_O2 * (C_O2 / (K_O2 + C_O2)) / 1000;
r_O2   = (nu_O2 / Y_O2) * C_X;


r= [nu_X , nu_E, C_O2sat, nu_O2, r_O2]';