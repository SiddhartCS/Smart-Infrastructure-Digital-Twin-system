function results = flow_simulation()
% FLOW_SIMULATION - Simulates fluid flow in a pipe
% Uses Hagen-Poiseuille equation for laminar flow

%% Input Parameters
D = 0.1;           % Pipe diameter (m)
L = 100;           % Pipe length (m)
mu = 0.001;        % Dynamic viscosity (Pa·s) for water
rho = 1000;        % Density (kg/m^3)
V = 2.0;           % Mean velocity (m/s)

%% Reynolds number calculation
A = pi * (D/2)^2;  % Cross-sectional area (m^2)
Re = (rho * V * D) / mu;

% Flow classification
if Re < 2000
    flow_type = 'Laminar';
    fprintf('  Flow is LAMINAR\n');
elseif Re < 4000
    flow_type = 'Transitional';
    fprintf('  Flow is TRANSITIONAL\n');
else
    flow_type = 'Turbulent';
    fprintf('  Flow is TURBULENT\n');
end

%% Pressure drop calculation
if Re < 2000  % Laminar flow - Hagen-Poiseuille
    pressure_drop = (128 * mu * L * V * A) / (pi * D^4);
    pressure_drop_formula = 'Hagen-Poiseuille';
else  % Turbulent flow - Darcy-Weisbach with Blasius correlation
    f = 0.316 / Re^0.25;  % Blasius friction factor
    pressure_drop = f * (L/D) * (rho * V^2 / 2);
    pressure_drop_formula = 'Darcy-Weisbach';
end

%% Velocity profile for laminar flow
r = linspace(0, D/2, 100);
if Re < 2000
    % Parabolic velocity profile for laminar flow
    v_profile = 2 * V * (1 - (2*r/D).^2);
else
    % Approximate profile for turbulent flow (1/7th power law)
    v_profile = V * (1 - (2*r/D)).^(1/7);
end

%% Generate data for plotting
% Pressure drop vs flow rate
flow_rate_range = linspace(0.001, 0.05, 50);  % m^3/s
pressure_drop_range = zeros(size(flow_rate_range));
Re_range = zeros(size(flow_rate_range));

for i = 1:length(flow_rate_range)
    Q = flow_rate_range(i);
    V_i = Q / A;
    Re_i = (rho * V_i * D) / mu;
    Re_range(i) = Re_i;
    
    if Re_i < 2000
        pressure_drop_range(i) = (128 * mu * L * Q) / (pi * D^4);
    else
        f_i = 0.316 / Re_i^0.25;
        pressure_drop_range(i) = f_i * (L/D) * (rho * V_i^2 / 2);
    end
end

%% Plot results
figure('Name', 'Fluid Flow Analysis', 'Position', [100, 100, 1200, 400]);

% Subplot 1: Pressure drop vs Flow rate
subplot(1,3,1);
plot(flow_rate_range*1000, pressure_drop_range, 'b-', 'LineWidth', 2);
xlabel('Flow Rate (L/s)');
ylabel('Pressure Drop (Pa)');
title('Pressure Drop vs Flow Rate');
grid on;
hold on;
plot(flow_rate_range*1000, pressure_drop_range, 'b-', 'LineWidth', 2);
xlim([0, max(flow_rate_range*1000)]);

% Subplot 2: Reynolds number vs Flow rate
subplot(1,3,2);
plot(flow_rate_range*1000, Re_range, 'g-', 'LineWidth', 2);
xlabel('Flow Rate (L/s)');
ylabel('Reynolds Number');
title('Reynolds Number vs Flow Rate');
grid on;
hold on;
yline(2000, 'r--', 'Laminar Limit', 'LineWidth', 1.5);
yline(4000, 'r--', 'Turbulent Start', 'LineWidth', 1.5);
legend('Re', 'Location', 'northwest');

% Subplot 3: Velocity profile
subplot(1,3,3);
plot(v_profile, r*1000, 'r-', 'LineWidth', 2);
xlabel('Velocity (m/s)');
ylabel('Radial Position (mm)');
title(sprintf('Velocity Profile - %s Flow', flow_type));
grid on;
ylim([0, D/2*1000]);

sgtitle('Fluid Flow Simulation Results');

%% Store results
results.D = D;
results.L = L;
results.V = V;
results.Re = Re;
results.flow_type = flow_type;
results.pressure_drop = pressure_drop;
results.pressure_drop_formula = pressure_drop_formula;
results.velocity_profile = v_profile;
results.radial_positions = r;

fprintf('  Pipe Diameter: %.2f m\n', D);
fprintf('  Pipe Length: %.1f m\n', L);
fprintf('  Flow Velocity: %.2f m/s\n', V);
fprintf('  Reynolds Number: %.0f\n', Re);
fprintf('  Pressure Drop: %.2f Pa\n', pressure_drop);
end