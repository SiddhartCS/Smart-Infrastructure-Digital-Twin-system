function results = pid_control()
% PID_CONTROL - Implements PID controller for flow regulation

%% System parameters
% Simplified first-order system transfer function: G(s) = K/(τs+1)
K = 1.5;        % System gain
tau = 2.0;      % Time constant (s)

%% PID parameters (tuned for good response)
% P Controller
Kp_P = 2.0;
Ki_P = 0;
Kd_P = 0;

% PI Controller
Kp_PI = 1.8;
Ki_PI = 0.5;
Kd_PI = 0;

% PID Controller
Kp_PID = 2.2;
Ki_PID = 0.8;
Kd_PID = 0.4;

%% Simulation parameters
dt = 0.01;          % Time step (s)
t_sim = 30;         % Simulation time (s)
t = 0:dt:t_sim;
n = length(t);

% Setpoint and disturbance
setpoint = 1.0;                     % Desired flow rate
disturbance_time = 15;              % Disturbance occurs at t=15s
disturbance_magnitude = -0.4;       % Step decrease in demand

%% Initialize controllers
% P Controller
y_P = zeros(1, n);
e_P = zeros(1, n);
u_P = zeros(1, n);
y_P(1) = 0;

% PI Controller
y_PI = zeros(1, n);
e_PI = zeros(1, n);
u_PI = zeros(1, n);
integral_PI = 0;
y_PI(1) = 0;

% PID Controller
y_PID = zeros(1, n);
e_PID = zeros(1, n);
u_PID = zeros(1, n);
integral_PID = 0;
prev_error_PID = 0;
y_PID(1) = 0;

%% Simulation loop
for k = 2:n
    % Time
    current_time = t(k);
    
    % Setpoint with disturbance
    if current_time >= disturbance_time
        current_setpoint = setpoint + disturbance_magnitude;
    else
        current_setpoint = setpoint;
    end
    
    %% P Controller
    e_P(k) = current_setpoint - y_P(k-1);
    u_P(k) = Kp_P * e_P(k);
    
    % System response (first-order)
    y_P(k) = y_P(k-1) + (dt/tau) * (K * u_P(k) - y_P(k-1));
    
    %% PI Controller
    e_PI(k) = current_setpoint - y_PI(k-1);
    integral_PI = integral_PI + e_PI(k) * dt;
    u_PI(k) = Kp_PI * e_PI(k) + Ki_PI * integral_PI;
    
    % System response (first-order)
    y_PI(k) = y_PI(k-1) + (dt/tau) * (K * u_PI(k) - y_PI(k-1));
    
    %% PID Controller
    e_PID(k) = current_setpoint - y_PID(k-1);
    integral_PID = integral_PID + e_PID(k) * dt;
    derivative_PID = (e_PID(k) - prev_error_PID) / dt;
    u_PID(k) = Kp_PID * e_PID(k) + Ki_PID * integral_PID + Kd_PID * derivative_PID;
    
    % System response (first-order)
    y_PID(k) = y_PID(k-1) + (dt/tau) * (K * u_PID(k) - y_PID(k-1));
    
    % Update previous error for PID
    prev_error_PID = e_PID(k);
end

%% Calculate performance metrics
% Settling time (within 2% of final value)
settling_time_P = calculate_settling_time(t, y_P, setpoint, 0.02);
settling_time_PI = calculate_settling_time(t, y_PI, setpoint, 0.02);
settling_time_PID = calculate_settling_time(t, y_PID, setpoint, 0.02);

% Overshoot
overshoot_P = max(0, (max(y_P) - setpoint) / setpoint * 100);
overshoot_PI = max(0, (max(y_PI) - setpoint) / setpoint * 100);
overshoot_PID = max(0, (max(y_PID) - setpoint) / setpoint * 100);

%% Plot results
figure('Name', 'PID Control Analysis', 'Position', [100, 100, 1200, 800]);

% Subplot 1: Step response comparison
subplot(2,1,1);
plot(t, y_P, 'r-', 'LineWidth', 1.5); hold on;
plot(t, y_PI, 'g-', 'LineWidth', 1.5);
plot(t, y_PID, 'b-', 'LineWidth', 1.5);
plot(t, ones(size(t))*setpoint, 'k--', 'LineWidth', 1);
plot(t, ones(size(t))*(setpoint + disturbance_magnitude), 'k:', 'LineWidth', 1);
xlabel('Time (s)');
ylabel('Flow Rate (m³/s)');
title('PID Controller Step Response Comparison');
legend('P Controller', 'PI Controller', 'PID Controller', ...
    'Setpoint', 'Disturbed Setpoint', 'Location', 'southeast');
grid on;
xlim([0, t_sim]);

% Subplot 2: Control effort comparison
subplot(2,1,2);
plot(t, u_P, 'r-', 'LineWidth', 1.5); hold on;
plot(t, u_PI, 'g-', 'LineWidth', 1.5);
plot(t, u_PID, 'b-', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Control Effort');
title('Control Signal Comparison');
legend('P Controller', 'PI Controller', 'PID Controller', 'Location', 'southeast');
grid on;
xlim([0, t_sim]);

sgtitle('PID Control System Simulation');

%% Additional performance plots
figure('Name', 'PID Performance Metrics', 'Position', [100, 100, 800, 400]);

% Performance comparison bar chart
controller_names = {'P', 'PI', 'PID'};
overshoot_values = [overshoot_P, overshoot_PI, overshoot_PID];
settling_values = [settling_time_P, settling_time_PI, settling_time_PID];

subplot(1,2,1);
bar(overshoot_values);
set(gca, 'XTickLabel', controller_names);
ylabel('Overshoot (%)');
title('Overshoot Comparison');
grid on;

subplot(1,2,2);
bar(settling_values);
set(gca, 'XTickLabel', controller_names);
ylabel('Settling Time (s)');
title('Settling Time Comparison');
grid on;

%% Store results
results.t = t;
results.y_P = y_P;
results.y_PI = y_PI;
results.y_PID = y_PID;
results.setpoint = setpoint;
results.disturbance_time = disturbance_time;
results.controller_type = 'PID (Best Performance)';
results.overshoot_P = overshoot_P;
results.overshoot_PI = overshoot_PI;
results.overshoot_PID = overshoot_PID;
results.settling_time = settling_time_PID;
results.settling_time_P = settling_time_P;
results.settling_time_PI = settling_time_PI;
results.settling_time_PID = settling_time_PID;

fprintf('  PID Controller Performance:\n');
fprintf('    Overshoot: %.2f%%\n', overshoot_PID);
fprintf('    Settling Time: %.2f s\n', settling_time_PID);
fprintf('  PI Controller Performance:\n');
fprintf('    Overshoot: %.2f%%\n', overshoot_PI);
fprintf('    Settling Time: %.2f s\n', settling_time_PI);
fprintf('  P Controller Performance:\n');
fprintf('    Overshoot: %.2f%%\n', overshoot_P);
fprintf('    Settling Time: %.2f s\n', settling_time_P);
end

function ts = calculate_settling_time(t, y, setpoint, tolerance)
    % Calculate settling time (time when response enters and stays within tolerance band)
    final_value = setpoint;
    band = tolerance * abs(final_value);
    
    % Find when response enters the band
    idx = find(abs(y - final_value) <= band, 1, 'first');
    
    if isempty(idx)
        ts = t(end);
    else
        % Check if it stays within band
        if all(abs(y(idx:end) - final_value) <= band)
            ts = t(idx);
        else
            ts = t(end);
        end
    end
end