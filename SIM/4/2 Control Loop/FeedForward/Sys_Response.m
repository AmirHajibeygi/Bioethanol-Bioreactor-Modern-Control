%% Lineariztion
clc
clear 
close all
x0  = [0.641917203860053, 12.883781777117390, 49.324586657786895, 6.114975319293420, 25.003471681423260, 25.003228053085060, 1000]';
u0 = [80, 50, 35, 1, 25, 50, 0.607, 0.435, 38, 0.970, 4.18, 1080, 0.139, 0.070]';
y0 = [];
ix = [];
iu = [1;2;3;4;5;6;7;8;9;10;11;12;13;14];
iy = [];

[x,u,y,dx] = trim('S04_Lin',x0,u0,y0,ix,iu,iy);
[A,B,C,D]  = linmod('S04_Lin',x,u0);

sys = ss(A,B,C,D);
Gs  = tf(sys);


%% FeedForward Controller Design
clc
DenD=cell2mat(Gs.Denominator(3,1));
NumD=cell2mat(Gs.Numerator(3,1));
Gs_D=tf(NumD,DenD);
NumD = -NumD;

DenP=cell2mat(Gs.Denominator(3,3));
NumP=cell2mat(Gs.Numerator(3,3));
Gs_P=tf(NumP,DenP);

Gs_CFF=tf(NumD,NumP);


%% Simulink Result
%clear
clc 
close all
%open_system('S04_FF.slx')
load_system('S04_FF.slx')
options=simset('Solver','ode23s','SrcWorkspace','Current');

T = 5000;
t = 0:0.1:T-0.1;
K1 = 49.324586657786895;


X_    = cell(1,3);
time_ = cell(1,3);




Csin0 = [1.6, 1.1];
Cs0 = [+2, 0, -2];

for i=1:3
    Cs = Cs0(i);
    for j=1:2
        Csin = Csin0(j);
        %out = sim('S04_FF',[0,T],options);
        set_param('S04_FF', 'SimulationCommand', 'start');
        time_{j} = out.tout;
        X_{j}    = out.X.Data;
        v = X_{j};
        H_{i}{j} = v;
        if j==2
            K2 = 49.324586657786895 + Cs;
            ti = [0, 200, 200, T];
            y = [K1, K1, K2, K2];

            figure
            hold on
            stairs(ti,  y,'k-.','LineWidth', 1.5,'DisplayName','setpoint'); 
            plot(time_{j-1},H_{i}{j-1}(:,3),'b-','linewidth',1.5,'DisplayName','+60%');
            plot(time_{j},H_{i}{j}(:,3),'r-','linewidth',1.5,'DisplayName','+10%');

            xlabel('time(h)'); ylabel('Substrate(g/L)'); title('Substrate Concentration Response ')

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

        end
    end
end








