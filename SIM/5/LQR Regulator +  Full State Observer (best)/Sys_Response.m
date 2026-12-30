clear; 
clc;
close all;

%% Linearized State Space Model

x0 = [0.641917203860053, 12.883781777117390, 49.324586657786895, 6.114975319293420, 25.003471681423260, 25.003228053085060, 1000]';
u0 = [80, 50, 35, 1, 25, 50, 0.607, 0.435, 38, 0.970, 4.18, 1080, 0.139, 0.070]';
y0 = [];
ix = [];
iu = [1;2;3;4;5;6;7;8;9;10;11;12;13;14];
iy = [];

[x,u,y,dx] = trim('S05_Lin',x0,u0,y0,ix,iu,iy);
[A,B,C,D] = linmod('S05_Lin',x,u);

%% Identify control inputs
control_idx = [2, 3, 4, 5, 6];  
fixed_idx = [1, 7, 8, 9, 10, 11, 12, 13, 14];

B_control = B(:, control_idx);
u0_control = u0(control_idx);

%% Controllability & Observability

Co = ctrb(A, B_control);
rank_Co = rank(Co);

Ob = obsv(A, C);
rank_Ob = rank(Ob);

lambda_OL = eig(A);

n_controllable = rank_Co;
C_sel = eye(n_controllable, size(A,1)); 

%% SERVO (Regulator) CONTROLLER DESIGN
n_states = size(A,1);
n_control = size(B_control,2);


Q_state = diag([100, 100, 100, 100, 100, 100, 1]);
Q_integral = diag(ones(n_controllable,1) * 10); 
Q_aug = blkdiag(Q_state, Q_integral);

R_aug = eye(n_control) * 1; 


A_aug = [A, zeros(n_states, n_controllable);
         -C_sel, zeros(n_controllable, n_controllable)];
B_aug = [B_control; zeros(n_controllable, n_control)];

Co_aug = ctrb(A_aug, B_aug);

if rank(Co_aug, 1e-6) == size(A_aug,1)
        [K_aug, ~, ~] = lqr(A_aug, B_aug, Q_aug, R_aug);
        K_x = K_aug(:, 1:n_states);
        K_i = K_aug(:, n_states+1:end);
    
else
    Q = diag([100, 100, 100, 100, 100, 100, 1]);
    R = eye(n_control) * 0.1;
    [K_x, ~, ~] = lqr(A, B_control, Q, R);
    K_i = zeros(n_control, n_controllable); 
end

%% OBSERVER DESIGN

Q_obs = eye(n_states) * 10; 
R_obs = eye(size(C,1)) * 1;  

[K_dual, ~, ~] = lqr(A', C', Q_obs, R_obs);
L = K_dual';


%% DISCRETE-TIME 
dt = 0.5;
sys_c = ss(A, B, C, D);
sys_d = c2d(sys_c, dt, 'zoh');

Ad = sys_d.A;
Bd = sys_d.B;
Cd = sys_d.C;

sys_obs_c = ss(A-L*C, L, eye(n_states), zeros(n_states, size(C,1)));
sys_obs_d = c2d(sys_obs_c, dt, 'tustin');
L_d = sys_obs_d.B;

%% SAVE PARAMETERS 
SP = [2.641917203860053, 37.883781777117390, 48.324586657786895, 6.114975319293420, 25.00, 25.00, 1000]';

controller.K_x = K_x;
controller.K_i = K_i;
controller.x_ref = SP;
controller.u0 = u0;
controller.control_idx = control_idx;
controller.C_sel = C_sel;
controller.n_controllable = n_controllable;
controller.dt = dt;
controller.A = A;
controller.B_control = B_control;

observer.L_d = L_d;
observer.x_ref = SP;
observer.Ad = Ad;
observer.Bd = Bd;
observer.Cd = Cd;
observer.dt = dt;

sim_params.u_min = [25; 0; 0; 25; 0];
sim_params.u_max = [80; 50; 1; 35; 100];
sim_params.control_idx = control_idx;
sim_params.dt = dt;
sim_params.C_sel = C_sel;
sim_params.n_controllable = n_controllable;

save('controller_params.mat', '-struct', 'controller', '-v7.3');
save('observer_params.mat', '-struct', 'observer', '-v7.3');
save('sim_params.mat', 'sim_params', '-v7.3');





%% Simulink Result
%clear
clc 
close all
%open_system('S05_SFOB.slx')
load_system('S05_SFOB.slx')
options=simset('Solver','ode23s','SrcWorkspace','Current');

T = 500;

%out = sim('S05_SFOB',[0,T],options);
set_param('S05_SFOB', 'SimulationCommand', 'start');
time = out.tout;
v    = out.X.Data;
u    = squeeze(out.U.Data)'; 
t= out.U.Time;


yl = {'Biomass(g/L)';'Bioethanol(g/L)';
    'Substrate(g/L)';'Oxygen(g/L)';
    'Bioreactor Temperature(C)';
    'Jacket Temperature(C)';
    'Active Bioreactor Volume(m^3)'};

ti = {'Biomass Concentration Response';
    'Bioethanol Concentration Response';
    'Substrate Concentration Response';
    'Oxygen Concentration Response';
    'Bioreactor Temperature Response';
    'Jacket Temperature Response';
    'Active Bioreactor Volume Response'};


figure
colors = hsv(7);

subplot(2,2,1)
hold on 
plot(time, v(:,1), 'color', colors(1,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(1),SP(1)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{1}); grid on

subplot(2,2,2)
hold on 
plot(time, v(:,2), 'color', colors(2,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(2),SP(2)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{2}); grid on

subplot(2,2,3)
hold on 
plot(time, v(:,3), 'color', colors(3,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(3),SP(3)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{3}); grid on

subplot(2,2,4)
hold on 
plot(time, v(:,4), 'color', colors(4,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(4),SP(4)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{4}); grid on

sgtitle('System Response')



figure
subplot(2,2,1)
hold on 
plot(time, v(:,5), 'color', colors(5,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(5),SP(5)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{5}); grid on

subplot(2,2,2)
hold on 
plot(time, v(:,6), 'color', colors(6,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(6),SP(6)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{6}); grid on



subplot(2,2,3)
hold on 
plot(time, v(:,7), 'color', colors(7,:), 'linewidth', 1.5);
plot([0,T-0.1],[SP(7),SP(7)],'k-.','LineWidth', 1.5,'DisplayName','setpoint')
xlabel('time(h)'); ylabel(yl{7}); grid on

sgtitle('System Response')


figure
colors = hsv(6);

subplot(3,2,1)
plot(t, u(:,1), 'color', colors(1,:), 'linewidth', 1.5, 'DisplayName', 'System');
xlabel('time(h)'); ylabel('C_{S,in}(g/L)'); grid on

subplot(3,2,2)
plot(t, u(:,2), 'color', colors(2,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('T_{in}(C)'); grid on

subplot(3,2,3)
plot(t, u(:,3), 'color', colors(3,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('F_{in}(L/h)'); grid on

subplot(3,2,4)
plot(t, u(:,4), 'color', colors(4,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('alpha'); grid on

subplot(3,2,5)
plot(t, u(:,5), 'color', colors(5,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('T_{j,in}(C)'); grid on

subplot(3,2,6)
plot(t, u(:,6), 'color', colors(6,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('F_{j}(L/h)'); grid on

sgtitle('LQR Controller Output')



figure
colors = hsv(8);

subplot(4,2,1)
plot(t, u(:,7), 'color', colors(1,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('Y_{SX}(g/g)'); grid on

subplot(4,2,2)
plot(t, u(:,8), 'color', colors(2,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('Y_{SE}(g/g)'); grid on

subplot(4,2,3)
plot(t, u(:,9), 'color', colors(3,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('K_{L}a_0(h^{-1})'); grid on

subplot(4,2,4)
plot(t, u(:,10), 'color', colors(4,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('Y_{O_2}(g/g)'); grid on

subplot(4,2,5)
plot(t, u(:,11), 'color', colors(5,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('C_{h,R}(J/g.K)'); grid on

subplot(4,2,6)
plot(t, u(:,12), 'color', colors(6,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('rho_{R}(g/L)'); grid on

subplot(4,2,7)
plot(t, u(:,13), 'color', colors(7,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('K_{E}'); grid on

subplot(4,2,8)
plot(t, u(:,14), 'color', colors(8,:), 'linewidth', 1.5);
xlabel('time(h)'); ylabel('K_{E1}'); grid on
sgtitle('LQR Controller Output')
