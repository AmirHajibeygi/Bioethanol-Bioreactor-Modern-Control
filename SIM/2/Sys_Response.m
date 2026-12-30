%% Simulink Result
% options=simset('Solver','ode23s','SrcWorkspace','Current');
% T=200;
% sim('S02',[0,T],options)
time=out.X.time';
X=out.X.Data;



figure;

subplot(3,1,1);
hold on
plot(time,X(:,1),'linewidth',1.5,'DisplayName','Biomass');
plot(time,X(:,2),'linewidth',1.5,'DisplayName','Bioethanol');
plot(time,X(:,3),'linewidth',1.5,'DisplayName','Substrate');
plot(time,X(:,4),'linewidth',1.5,'DisplayName','Oxygen');
%ylim([0 1.05*max(x_{1})]);
xlabel('time(h)');ylabel('Concentration(g/L)');title('OpenLoop Response');
lgd = legend('NumColumns', 2, 'Location', 'best');
lgd.FontSize = 10;
grid on

subplot(3,1,2); 
hold on
plot(time,X(:,5),'linewidth',1.5,'DisplayName','Bioreactor Temperature');
plot(time,X(:,6),'linewidth',1.5,'DisplayName','Jacket Temperature');
xlabel('time(h)');ylabel('Temperature(C)'); 
lgd = legend('NumColumns', 2, 'Location', 'best');
lgd.FontSize = 10;
grid on

subplot(3,1,3); 
hold on
plot(time,X(:,7),'linewidth',1.5,'DisplayName','Active Bioreactor Volume');
xlabel('time(h)');ylabel('Volume(m^3)'); 
lgd = legend('Location', 'northeast');
lgd.FontSize = 10;
grid on



figure;
hold on
subplot(4,1,1); plot(time,X(:,1),'linewidth',1.5,'Color',[1 0 0]);
ylim([0 1.2*max(X(:,1))]);xlabel('time(h)');ylabel('Biomass(g/L)');title('OpenLoop Response');grid on
subplot(4,1,2); plot(time,X(:,2),'linewidth',1.5,'Color',[1 0 0]);
ylim([0 1.2*max(X(:,2))]);xlabel('time(h)');ylabel('Bioethanol(g/L)'); grid on
subplot(4,1,3); plot(time,X(:,3),'linewidth',1.5,'Color',[1 0 0]);
ylim([0 1.2*max(X(:,3))]);xlabel('time(h)');ylabel('Substrate(g/L)'); grid on
subplot(4,1,4); plot(time,X(:,4),'linewidth',1.5,'Color',[1 0 0]);
ylim([0 1.2*max(X(:,4))]);xlabel('time(h)');ylabel('Oxygen(g/L)'); grid on





