clc, clear, close all;

%This script determines the required exit speed and exit angle for
%achieving a desired altitude and range. The trajectory prediction includes the
%effects of air resistance.
%
%This code is in part an adaption of the derivation at the following website:
%https://web.archive.org/web/20180328175508/http://wps.aw.com/wps/media/objects/877/898586/topics/topic01.pdf

%% Assumptions

% (1) The projectile is assumed to be a particle
% (2) The air is still so that the velocity of the projectile is the
%     velocity relative to the ground and to the air.
% (3) The particle does not rotate
% (4) The projectile does not pitch or yaw
% (5) Two-dimensional motion
% (6) Constant acceleration over a small time interval 'delta_t'
% (7) Standard day density varying with altitude
% (8) Circular cross-section area
% (9) The projectile is at zero acceleration at the barrel exit

%% Inputs
W = 2.02;                         % [lbf] weight of projectile
CD = 0.30;                        % [-] drag coefficient
diam = 0.090 * 3.28084;           % [ft] diameter of the projectile
A = pi * (diam/2)^2;              % [ft^2] max cross-sectional area of projectile
g = 32.174;                       % [ft/s^2] gravity
m = W / g;                        % [slug] mass of projectile
t_max = 30;                       % [s] maximum time for trajectory
delta_t = 0.1;                    % [s] time step for numerical integration
t_init = 0;                       % [s] initial time
x_init = 0;                       % [ft] initial x-position

Assumptions_and_Inputs={'Mass','Exit X Position','Time Step','Max Time','Max Cross-Section Area','Drag Coefficient','Sea-Level Density'};
Value=[m; x_init; delta_t; t_max; A; CD; 0.00237691579994706];
Units={'slug';'ft';'sec';'sec';'ft^2';'-';'slug/ft^3'};
Description={'Projectile Mass';'Horizontal position of barrel tip';'Assumed const accel over this time step';'Max run time for one launch';'Max cross-sectional area of projectile';'Assumed total drag coefficient';'Sea-level density (hardcoded standard day value)'};
Assumptions=table(Value,Units,Description,'RowNames',Assumptions_and_Inputs)

%% Calculation

theta_deg = [45, 47.90430746, 50.94716284, 54.10951526, 57.05332847, ...
             60.0901601, 63.23669432, 66.27298129, 69.30823602, 72.32860457, ...
             75.37654374, 78.42118828, 81.49857257, 84.49435856, 87.61235248, 90];
yinit_ft  = [7.3, 7.605, 7.9075, 8.200833333, 8.455, 8.695833333, 8.924166667, ...
             9.121666667, 9.296666667, 9.4475, 9.576666667, 9.6825, 9.764166667, ...
             9.82, 9.8525, 9.86];

p = polyfit(theta_deg, yinit_ft, 2);

v_exit = linspace(1, 300, 401);
theta  = 45:0.1:85;

alt_max  = zeros(length(v_exit), length(theta));
range    = zeros(length(v_exit), length(theta));
v_impact = zeros(length(v_exit), length(theta));

h = waitbar(0, 'Please Wait...');

for i = 1:length(v_exit)

    for j = 1:length(theta)

        v_x_init = v_exit(i) * cosd(theta(j));
        v_y_init = v_exit(i) * sind(theta(j));
        y_init   = polyval(p, theta(j));

        [~, x, y, ~, ~, v, ~, ~] = get_projectile_trajectory( ...
            g, m, CD, A, t_max, delta_t, t_init, x_init, y_init, v_x_init, v_y_init);

        alt_max(i, j)  = max(y);
        range(i, j)    = max(x);
        v_impact(i, j) = v(end);

    end

    waitbar(i / length(v_exit), h);

end

close(h);

fig1 = figure('Color', 'w');
meshc(theta, v_exit, alt_max)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
zlabel('Maximum Height [ft]')
title('Max Altitude vs Exit Angle and Velocity')
colorbar;
box on
exportgraphics(fig1, 'p3_max_height_surface.png', 'Resolution', 300);

fig2 = figure('Color', 'w');
meshc(theta, v_exit, range)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
zlabel('Range [ft]')
title('Range vs Exit Angle and Velocity')
colorbar;
box on
exportgraphics(fig2, 'p3_range_surface.png', 'Resolution', 300);

fig3 = figure('Color', 'w');
meshc(theta, v_exit, v_impact)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
zlabel('Impact Velocity [ft/s]')
title('Impact Velocity vs Exit Angle and Velocity')
colorbar;
box on
exportgraphics(fig3, 'p3_impact_velocity_surface.png', 'Resolution', 300);

fig4 = figure('Color', 'w');
fig4.Position = [100 100 1800 520];

subplot(1,3,1)
contour(theta, v_exit, alt_max, 20)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
title('Max Altitude [ft]')
colorbar;

subplot(1,3,2)
contour(theta, v_exit, range, 20)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
title('Range [ft]')
colorbar;

subplot(1,3,3)
contour(theta, v_exit, v_impact, 20)
xlabel('Exit Angle [deg]')
ylabel('Exit Velocity [ft/s]')
title('Impact Velocity [ft/s]')
colorbar;

exportgraphics(fig4, 'p3_summary_contours.png', 'Resolution', 300);

max_height_achievable_ft  = max(max(alt_max))
max_range_achievable_ft   = max(max(range))
max_impact_velocity_fps   = max(max(v_impact))

[i_h, j_h] = find(alt_max == max_height_achievable_ft);
exit_angle_for_max_height_deg      = theta(j_h)
exit_velocity_for_max_height_fps   = v_exit(i_h)

[i_r, j_r] = find(range == max_range_achievable_ft);
exit_angle_for_max_range_deg       = theta(j_r)
exit_velocity_for_max_range_fps    = v_exit(i_r)

[i_v, j_v] = find(v_impact == max_impact_velocity_fps);
exit_angle_for_max_impact_velocity_deg     = theta(j_v)
exit_velocity_for_max_impact_velocity_fps  = v_exit(i_v)

save('p3_trajectory_data.mat', ...
    'alt_max', 'range', 'v_impact', ...
    'max_height_achievable_ft', 'max_range_achievable_ft', 'max_impact_velocity_fps', ...
    'exit_angle_for_max_height_deg', 'exit_velocity_for_max_height_fps', ...
    'exit_angle_for_max_range_deg', 'exit_velocity_for_max_range_fps', ...
    'exit_angle_for_max_impact_velocity_deg', 'exit_velocity_for_max_impact_velocity_fps')