clc; clear; close all;
% Example single-run driver for get_projectile_trajectory (English units).
% Figure 1: y vs x
% Figure 2: x and y vs t
% Figure 3: v, v_x, v_y vs t
% Figure 4: a_x and a_y vs t

%% Inputs
W = 2.02;                         % [lbf]
CD = 0.30;                        % [-]
diam = 0.090 * 3.28084;           % [ft]
A = pi * (diam/2)^2;              % [ft^2]
m = W / 32.174;                   % [slug]
g = 32.174;                       % [ft/s^2]
t_max = 30;                       % [s]
delta_t = 0.1;                    % [s]
t_init = 0;                       % [s]
x_init = 0;                       % [ft]
y_init = 2.5 * 3.28084;           % [ft]
v0 = 153;                         % [ft/s]
theta_deg = 65;                   % [deg]
v_x_init = v0 * cosd(theta_deg);  % [ft/s]
v_y_init = v0 * sind(theta_deg);  % [ft/s]

%% Solve trajectory
[t, x, y, v_x, v_y, v, a_x, a_y] = get_projectile_trajectory( ...
    g, m, CD, A, t_max, delta_t, t_init, x_init, y_init, v_x_init, v_y_init);

%% Figure 1: y vs x
fig1 = figure('Color', 'w');
plot(x, y, '-', 'LineWidth', 1.5);
xlabel('x [ft]');
ylabel('y [ft]');
title('Height vs Range');
apply_plot_style(gca);
exportgraphics(fig1, 'p2_trajectory_y_vs_x.png', 'Resolution', 300);

%% Figure 2: x and y vs t
fig2 = figure('Color', 'w');
hold on
plot(t, x, '-',  'LineWidth', 1.5);
plot(t, y, '--', 'LineWidth', 1.5);
hold off
xlabel('Time [s]');
ylabel('Position [ft]');
title('Position vs Time');
legend('x (horizontal)', 'y (vertical)', 'Location', 'best');
apply_plot_style(gca);
exportgraphics(fig2, 'p2_position_vs_time.png', 'Resolution', 300);

%% Figure 3: velocities vs t
fig3 = figure('Color', 'w');
hold on
plot(t, v,   '-',  'LineWidth', 1.5);
plot(t, v_x, '--', 'LineWidth', 1.5);
plot(t, v_y, ':',  'LineWidth', 1.5);
hold off
xlabel('Time [s]');
ylabel('Velocity [ft/s]');
title('Velocity vs Time');
legend('v (total)', 'v_x (horizontal)', 'v_y (vertical)', 'Location', 'best');
apply_plot_style(gca);
exportgraphics(fig3, 'p2_velocity_vs_time.png', 'Resolution', 300);

%% Figure 4: accelerations vs t
% Build a time vector that is the same length as a_x
t_acc = t(1:length(a_x));
fig4 = figure('Color', 'w');
hold on
plot(t_acc, a_x, '-',  'LineWidth', 1.5);
plot(t_acc, a_y, '--', 'LineWidth', 1.5);
hold off
xlabel('Time [s]');
ylabel('Acceleration [ft/s^2]');
title('Acceleration vs Time');
legend('a_x (horizontal)', 'a_y (vertical)', 'Location', 'best');
apply_plot_style(gca);
exportgraphics(fig4, 'p2_acceleration_vs_time.png', 'Resolution', 300);

%% Console summary
fprintf('Flight time: %.3f s\n',   t(end)-t(1));
fprintf('Range: %.3f ft\n',        x(end)-x(1));
fprintf('Max height: %.3f ft\n',   max(y));
fprintf('Impact Velocity: %.3f ft/s\n', v(end));

flight_time_s       = t(end) - t(1);
range_ft            = x(end) - x(1);
max_height_ft       = max(y);
impact_velocity_fps = v(end);
save('p2_trajectory_summary.mat', 'flight_time_s', 'range_ft', 'max_height_ft', 'impact_velocity_fps');

function apply_plot_style(ax)
% Apply consistent polished formatting to an axes.
    grid(ax, 'on');
    grid(ax, 'minor');
    ax.GridColor        = [191 191 191]/255;
    ax.MinorGridColor   = [191 191 191]/255;
    ax.GridLineStyle    = '-';
    ax.MinorGridLineStyle = '-';
    ax.GridLineWidth    = 0.75;
    ax.MinorGridLineWidth = 0.75;
    ax.XMinorTick       = 'on';
    ax.YMinorTick       = 'on';
    ax.TickDir          = 'in';
    ax.TickLength       = [0.01 0.01];
    ax.FontSize         = 10;
    ax.LineWidth        = 1.0;
    ax.FontName         = 'Times New Roman';
end