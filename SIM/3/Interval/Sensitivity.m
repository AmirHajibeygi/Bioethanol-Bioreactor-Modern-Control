%% Simulink Result
%clear
clc 
close all
%open_system('S03.slx')
load_system('S03.slx')
options=simset('Solver','ode23s','SrcWorkspace','Current');

T = 500;
t = 0:0.1:T-0.1;
A = [10 -10];
O = [0.6520, 15.2124, 28.9547, 6.1113, 25.0235, 25.0229, 1000]';


B={'Biomass(g/L)';
   'Bioethanol(g/L)';
   'Substrate(g/L)';
   'Oxygen(g/L)';
   'Bioreactor Temperature(C)';
   'Jacket Temperature(C)';
   'Bioreactor Active Volume.'};


C={'System Response to C_{Sin} Step Change ';
   'System Response to T_{in} Step Change';
   'System Response to F_{in} Step Change';
   'System Response to T_{jin} Step Change ';
   'System Response to F_{jin} Step Change';
   'System Response to Y_{SX} Step Change';
   'System Response to Y_{SE} Step Change ';
   'System Response to K_{L}a_{0} Step Change';
   'System Response to Y_{O2} Step Change';
   'System Response to C_{h,R} Step Change ';
   'System Response to rho_{R} Step Change';
   'System Response to K_{E} Step Change';
   'System Response to K_{E1} Step Change'};

CSin0 = [A,zeros(1,24)];
Tin0  = [zeros(1,2),A,zeros(1,22)];
Fin0  = [zeros(1,4),A,zeros(1,20)];
Tjin0 = [zeros(1,6),A,zeros(1,18)];
Fjin0 = [zeros(1,8),A,zeros(1,16)];
YSX0  = [zeros(1,10),A,zeros(1,14)];
YSE0  = [zeros(1,12),A,zeros(1,12)];
KLA00 = [zeros(1,14),A,zeros(1,10)];
YO20  = [zeros(1,16),A,zeros(1,8)];
ChR0  = [zeros(1,18),A,zeros(1,6)];
rhoR0 = [zeros(1,20),A,zeros(1,4)];
KE0   = [zeros(1,22),A,zeros(1,2)];
KE10  = [zeros(1,24),A];


x_    = cell(1,26);
H_    = cell(1,26);
X_    = cell(1,26);
time_ = cell(1,26);
R     = cell(1,7);




for i=1:26
    CSin = CSin0(i); Tin  = Tin0(i);
    Fin  = Fin0(i);  Tjin = Tjin0(i);
    Fj   = Fjin0(i); YSX  = YSX0(i);
    YSE  = YSE0(i);  KLa0 = KLA00(i);
    YO2  = YO20(i);  ChR  = ChR0(i);
    rhoR = rhoR0(i); KE   = KE0(i); 
    KE1  = KE10(i);

%     sim('S03',[0,T],options);
    set_param('S03', 'SimulationCommand', 'start');
    time_{i} = out.tout;
    X_{i}    = out.X.Data;
    v = X_{i};

    for j=1:7
        H_{i}{j} = v(:,j);

        if mod(i,2)==0
            k = floor(i/2);
            Rss = O(j);
            R{j}{i-1} = H_{i-1}{j}(end)-Rss;
            R{j}{i} = H_{i}{j}(end)-Rss;

            figure
            hold on
            plot(t,ones(length(t),1)*O(j),'k','linewidth',1.5,'DisplayName','setpoint');
            plot(time_{i-1},H_{i-1}{j},'b-','linewidth',1.5,'DisplayName','+10%');
            plot(time_{i},H_{i}{j},'r-.','linewidth',1.5,'DisplayName','-10%');

            xlabel('time(h)'); ylabel(B{j}); title(C{k})

            lgd = legend('Location', 'best');

            lgd.FontSize = 10;
            grid on
        end
    end
end


