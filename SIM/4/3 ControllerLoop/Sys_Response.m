%% Simulink Result
%clear
clc 
close all
%open_system('S04_3CL.slx')
load_system('S04_3CL.slx')
options=simset('Solver','ode23s','SrcWorkspace','Current');

T = 3000;
t = 0:0.1:T-0.1;
K1 = 12.883781777117390;


X_    = cell(1,3);
time_ = cell(1,3);




Csin0 = [1.6, 1.1, 0.9];
Ce0 = [+2, 0];

for i=1:2
    Ce = Ce0(i);
    for j=1:2
        Csin = Csin0(j);
        %out = sim('S04_3CL',[0,T],options);
        set_param('S04_3CL', 'SimulationCommand', 'start');
        time_{j} = out.tout;
        X_{j}    = out.X.Data;
        v = X_{j};
        H_{i}{j} = v;
        if j==2
            K2 = 12.883781777117390 + Ce;
            ti = [0, 200, 200, T];
            y = [K1, K1, K2, K2];

            figure
            hold on
            stairs(ti,  y,'k-.','LineWidth', 1.5,'DisplayName','setpoint'); 
            plot(time_{j-1},H_{i}{j-1}(:,2),'b-','linewidth',1.5,'DisplayName','+60%');
            plot(time_{j},H_{i}{j}(:,2),'r-','linewidth',1.5,'DisplayName','+10%');
            

            xlabel('time(h)'); ylabel('Substrate(g/L)'); title('Bioethanol Concentration Response ')

            lgd = legend('Location', 'best');

            lgd.FontSize = 10;
            grid on

            figure
            hold on
            plot(time_{j-1},H_{i}{j-1}(:,3),'b-','linewidth',1.5,'DisplayName','+60%');
            plot(time_{j},H_{i}{j}(:,3),'r-','linewidth',1.5,'DisplayName','+10%');

            xlabel('time(h)'); ylabel('Substrate(g/L)'); title('Substrate Concentration Response')

            lgd = legend('Location', 'best');

            lgd.FontSize = 10;
            grid on



            figure
            hold on
            plot([0,T-0.1],[25.003471681423260,25.003471681423260],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
            plot(time_{j-1},H_{i}{j-1}(:,5),'b-','linewidth',1.5,'DisplayName','+60%');
            plot(time_{j},H_{i}{j}(:,5),'r-','linewidth',1.5,'DisplayName','+10%');
            

            xlabel('time(h)'); ylabel('Bioreactor Temperature(C)'); title('Bioreactor Temperature Response')

            lgd = legend('Location', 'best');

            lgd.FontSize = 10;
            grid on



            figure
            hold on
            tim = [0, 200, 200, T];
            y = [1000, 1000, 1100, 1100];
            stairs(tim,  y,'k-.','LineWidth', 1.5,'DisplayName','setpoint');
            plot(time_{j-1},H_{i}{j-1}(:,7),'b-','linewidth',1.5,'DisplayName','+60%');
            plot(time_{j},H_{i}{j}(:,7),'r-','linewidth',1.5,'DisplayName','+10%');
            
            xlabel('time(h)'); ylabel('Bioreactor Active Volume(L)'); title('Bioreactor Active Volume Response')

            lgd = legend('Location', 'best');

            lgd.FontSize = 10;
            grid on


        end
    end
end
