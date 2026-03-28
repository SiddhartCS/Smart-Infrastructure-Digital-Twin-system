%% Smart Infrastructure Digital Twin - Interactive Main Script
% This version allows user input for all parameters


clear all; close all; clc;

%% Display Welcome Message
fprintf('\n========================================\n');
fprintf('   SMART INFRASTRUCTURE DIGITAL TWIN   \n');
fprintf('   Interactive Simulation System       \n');
fprintf('========================================\n\n');

%% Main Menu Loop
run_simulation = true;
while run_simulation
    % Display Main Menu
    fprintf('\n--- MAIN MENU ---\n');
    fprintf('1. Run Complete Simulation\n');
    fprintf('2. Run Beam Analysis Only\n');
    fprintf('3. Run Fluid Flow Analysis Only\n');
    fprintf('4. Run PID Control Only\n');
    fprintf('5. Load Saved Data\n');
    fprintf('6. Exit\n');
    
    choice = input('\nSelect option (1-6): ', 's');
    
    switch choice
        case '1'
            % Complete simulation
            [beam_results, flow_results, pid_results, prediction_results] = run_complete_simulation();
            
        case '2'
            % Beam only
            beam_results = run_beam_simulation();
            
        case '3'
            % Flow only
            flow_results = run_flow_simulation();
            
        case '4'
            % PID only
            pid_results = run_pid_simulation();
            
        case '5'
            % Load saved data
            if exist('data.mat', 'file')
                load('data.mat');
                fprintf('\n✓ Data loaded successfully from data.mat\n');
                display_results_summary(beam_results, flow_results, pid_results, prediction_results);
            else
                fprintf('\n✗ No saved data found. Run simulation first.\n');
            end
            
        case '6'
            fprintf('\nExiting system. Goodbye!\n');
            run_simulation = false;
            
        otherwise
            fprintf('\nInvalid option. Please try again.\n');
    end
end

%% Function definitions (must be at the end of the script)
function [beam_results, flow_results, pid_results, prediction_results] = run_complete_simulation()
    fprintf('\n--- RUNNING COMPLETE SIMULATION ---\n');
    
    % Get and run beam parameters
    beam_params = get_beam_parameters();
    beam_results = run_beam_analysis(beam_params);
    
    % Get and run flow parameters
    flow_params = get_flow_parameters();
    flow_results = run_flow_analysis(flow_params);
    
    % Get and run PID parameters
    pid_params = get_pid_parameters();
    pid_results = run_pid_analysis(pid_params);
    
    % Run prediction
    prediction_results = run_prediction(beam_results, flow_results, pid_results);
    
    % Save results
    save('data.mat', 'beam_results', 'flow_results', 'pid_results', 'prediction_results');
    fprintf('\n✓ All results saved to data.mat\n');
    
    % Display summary
    display_results_summary(beam_results, flow_results, pid_results, prediction_results);
end

function beam_results = run_beam_simulation()
    fprintf('\n--- BEAM STRUCTURAL ANALYSIS ---\n');
    beam_params = get_beam_parameters();
    beam_results = run_beam_analysis(beam_params);
    fprintf('\n✓ Beam analysis completed\n');
end

function flow_results = run_flow_simulation()
    fprintf('\n--- FLUID FLOW ANALYSIS ---\n');
    flow_params = get_flow_parameters();
    flow_results = run_flow_analysis(flow_params);
    fprintf('\n✓ Flow analysis completed\n');
end

function pid_results = run_pid_simulation()
    fprintf('\n--- PID CONTROL ANALYSIS ---\n');
    pid_params = get_pid_parameters();
    pid_results = run_pid_analysis(pid_params);
    fprintf('\n✓ PID analysis completed\n');
end

function params = get_beam_parameters()
    fprintf('\n--- BEAM PARAMETERS ---\n');
    fprintf('Press Enter to use default values\n\n');
    
    % Beam length
    default_L = 5.0;
    input_str = input(sprintf('Beam length (m) [default: %.1f]: ', default_L), 's');
    if isempty(input_str)
        params.L = default_L;
    else
        params.L = str2double(input_str);
    end
    
    % Load
    default_W = 10000;
    input_str = input(sprintf('Applied load at center (N) [default: %.0f]: ', default_W), 's');
    if isempty(input_str)
        params.W = default_W;
    else
        params.W = str2double(input_str);
    end
    
    % Material selection
    fprintf('\nMaterial Options:\n');
    fprintf('1. Steel (E = 200 GPa, Allowable = 250 MPa)\n');
    fprintf('2. Aluminum (E = 70 GPa, Allowable = 150 MPa)\n');
    fprintf('3. Concrete (E = 30 GPa, Allowable = 20 MPa)\n');
    fprintf('4. Custom\n');
    
    material_choice = input('Select material (1-4) [default: 1]: ', 's');
    if isempty(material_choice)
        material_choice = '1';
    end
    
    switch material_choice
        case '1'
            params.E = 200e9;
            params.material_name = 'Steel';
            params.allowable_stress = 250e6;
        case '2'
            params.E = 70e9;
            params.material_name = 'Aluminum';
            params.allowable_stress = 150e6;
        case '3'
            params.E = 30e9;
            params.material_name = 'Concrete';
            params.allowable_stress = 20e6;
        case '4'
            default_E = 200e9;
            input_str = input(sprintf('Young''s Modulus (Pa) [default: %.0e]: ', default_E), 's');
            if isempty(input_str)
                params.E = default_E;
            else
                params.E = str2double(input_str);
            end
            params.material_name = 'Custom';
            params.allowable_stress = input('Allowable stress (Pa): ');
        otherwise
            params.E = 200e9;
            params.material_name = 'Steel';
            params.allowable_stress = 250e6;
    end
    
    % Cross-section selection
    fprintf('\nCross-section Options:\n');
    fprintf('1. Rectangular (b=0.1m, h=0.2m)\n');
    fprintf('2. Circular (d=0.15m)\n');
    fprintf('3. I-beam (standard)\n');
    fprintf('4. Custom\n');
    
    section_choice = input('Select section (1-4) [default: 1]: ', 's');
    if isempty(section_choice)
        section_choice = '1';
    end
    
    switch section_choice
        case '1'
            params.b = 0.1;
            params.h = 0.2;
            params.I = (params.b * params.h^3) / 12;
            params.section_type = 'Rectangular';
        case '2'
            d = 0.15;
            params.I = pi * d^4 / 64;
            params.section_type = 'Circular';
        case '3'
            % Simplified I-beam dimensions
            params.I = 1.5e-5;
            params.section_type = 'I-beam';
        case '4'
            params.I = input('Moment of inertia (m^4): ');
            params.section_type = 'Custom';
        otherwise
            params.b = 0.1;
            params.h = 0.2;
            params.I = (params.b * params.h^3) / 12;
            params.section_type = 'Rectangular';
    end
    
    % Display summary
    fprintf('\n--- BEAM PARAMETERS SUMMARY ---\n');
    fprintf('Length: %.2f m\n', params.L);
    fprintf('Load: %.0f N\n', params.W);
    fprintf('Material: %s (E = %.2f GPa)\n', params.material_name, params.E/1e9);
    fprintf('Section: %s\n', params.section_type);
    fprintf('Moment of Inertia: %.2e m^4\n', params.I);
end

function params = get_flow_parameters()
    fprintf('\n--- FLUID FLOW PARAMETERS ---\n');
    fprintf('Press Enter to use default values\n\n');
    
    % Pipe diameter
    default_D = 0.1;
    input_str = input(sprintf('Pipe diameter (m) [default: %.2f]: ', default_D), 's');
    if isempty(input_str)
        params.D = default_D;
    else
        params.D = str2double(input_str);
    end
    
    % Pipe length
    default_L = 100;
    input_str = input(sprintf('Pipe length (m) [default: %.0f]: ', default_L), 's');
    if isempty(input_str)
        params.L = default_L;
    else
        params.L = str2double(input_str);
    end
    
    % Fluid selection
    fprintf('\nFluid Options:\n');
    fprintf('1. Water (ρ=1000 kg/m³, μ=0.001 Pa·s)\n');
    fprintf('2. Oil (ρ=800 kg/m³, μ=0.1 Pa·s)\n');
    fprintf('3. Air (ρ=1.2 kg/m³, μ=1.8e-5 Pa·s)\n');
    fprintf('4. Custom\n');
    
    fluid_choice = input('Select fluid (1-4) [default: 1]: ', 's');
    if isempty(fluid_choice)
        fluid_choice = '1';
    end
    
    switch fluid_choice
        case '1'
            params.rho = 1000;
            params.mu = 0.001;
            params.fluid_name = 'Water';
        case '2'
            params.rho = 800;
            params.mu = 0.1;
            params.fluid_name = 'Oil';
        case '3'
            params.rho = 1.2;
            params.mu = 1.8e-5;
            params.fluid_name = 'Air';
        case '4'
            params.rho = input('Density (kg/m³): ');
            params.mu = input('Dynamic viscosity (Pa·s): ');
            params.fluid_name = 'Custom';
        otherwise
            params.rho = 1000;
            params.mu = 0.001;
            params.fluid_name = 'Water';
    end
    
    % Flow velocity
    default_V = 2.0;
    input_str = input(sprintf('Mean flow velocity (m/s) [default: %.1f]: ', default_V), 's');
    if isempty(input_str)
        params.V = default_V;
    else
        params.V = str2double(input_str);
    end
    
    % Display summary
    fprintf('\n--- FLOW PARAMETERS SUMMARY ---\n');
    fprintf('Pipe: D=%.3f m, L=%.1f m\n', params.D, params.L);
    fprintf('Fluid: %s (ρ=%.1f kg/m³, μ=%.2e Pa·s)\n', params.fluid_name, params.rho, params.mu);
    fprintf('Velocity: %.2f m/s\n', params.V);
end

function params = get_pid_parameters()
    fprintf('\n--- PID CONTROL PARAMETERS ---\n');
    fprintf('Press Enter to use default values\n\n');
    
    % Controller selection
    fprintf('Controller Options:\n');
    fprintf('1. Use optimized PID gains (recommended)\n');
    fprintf('2. Manual gain tuning\n');
    
    control_choice = input('Select option (1-2) [default: 1]: ', 's');
    if isempty(control_choice)
        control_choice = '1';
    end
    
    if strcmp(control_choice, '1')
        % Optimized gains
        params.Kp = 2.2;
        params.Ki = 0.8;
        params.Kd = 0.4;
        params.tuning_method = 'Optimized';
    else
        % Manual tuning
        fprintf('\nEnter PID gains:\n');
        params.Kp = input('Proportional gain (Kp): ');
        params.Ki = input('Integral gain (Ki): ');
        params.Kd = input('Derivative gain (Kd): ');
        params.tuning_method = 'Manual';
    end
    
    % Setpoint
    default_setpoint = 1.0;
    input_str = input(sprintf('Desired flow rate (m³/s) [default: %.1f]: ', default_setpoint), 's');
    if isempty(input_str)
        params.setpoint = default_setpoint;
    else
        params.setpoint = str2double(input_str);
    end
    
    % Disturbance
    default_disturbance = -0.4;
    input_str = input(sprintf('Disturbance magnitude (m³/s) [default: %.1f]: ', default_disturbance), 's');
    if isempty(input_str)
        params.disturbance = default_disturbance;
    else
        params.disturbance = str2double(input_str);
    end
    
    % Disturbance time
    default_time = 15;
    input_str = input(sprintf('Disturbance time (s) [default: %.0f]: ', default_time), 's');
    if isempty(input_str)
        params.disturbance_time = default_time;
    else
        params.disturbance_time = str2double(input_str);
    end
    
    % Display summary
    fprintf('\n--- PID PARAMETERS SUMMARY ---\n');
    fprintf('Tuning: %s\n', params.tuning_method);
    fprintf('Gains: Kp=%.2f, Ki=%.2f, Kd=%.2f\n', params.Kp, params.Ki, params.Kd);
    fprintf('Setpoint: %.2f m³/s\n', params.setpoint);
    fprintf('Disturbance: %.2f m³/s at t=%.1f s\n', params.disturbance, params.disturbance_time);
end

function results = run_beam_analysis(params)
    % Extract parameters
    L = params.L;
    W = params.W;
    E = params.E;
    I = params.I;
    allowable_stress = params.allowable_stress;
    
    % Calculations
    M_max = (W * L) / 4;
    
    % For stress calculation, need height if available
    if isfield(params, 'h')
        h = params.h;
        sigma_max = (M_max * (h/2)) / I;
    else
        % Approximate using I and typical dimensions
        sigma_max = (M_max * 0.1) / I;
    end
    
    delta_max = (W * L^3) / (48 * E * I);
    
    % Safety check
    safety_status = sigma_max < allowable_stress;
    
    % Generate plots
    figure('Name', 'Beam Structural Analysis', 'Position', [100, 100, 1200, 400]);
    
    % Stress vs Load
    load_range = linspace(0, W*2, 50);
    stress_vs_load = zeros(size(load_range));
    for i = 1:length(load_range)
        M = (load_range(i) * L) / 4;
        if isfield(params, 'h')
            stress_vs_load(i) = (M * (h/2)) / I / 1e6;
        else
            stress_vs_load(i) = (M * 0.1) / I / 1e6;
        end
    end
    
    subplot(1,3,1);
    plot(load_range, stress_vs_load, 'b-', 'LineWidth', 2);
    xlabel('Load (N)');
    ylabel('Maximum Stress (MPa)');
    title(sprintf('Stress vs Load (%s)', params.material_name));
    grid on;
    hold on;
    yline(allowable_stress/1e6, 'r--', 'Allowable', 'LineWidth', 1.5);
    
    % Deflection along beam
    x = linspace(0, L, 100);
    deflection = zeros(size(x));
    for i = 1:length(x)
        if x(i) <= L/2
            deflection(i) = (W * x(i) / (48 * E * I)) * (3*L^2 - 4*x(i)^2);
        else
            deflection(i) = (W * (L-x(i)) / (48 * E * I)) * (3*L^2 - 4*(L-x(i))^2);
        end
    end
    deflection = deflection * 1000;
    
    subplot(1,3,2);
    plot(x, deflection, 'g-', 'LineWidth', 2);
    xlabel('Position (m)');
    ylabel('Deflection (mm)');
    title('Deflection Distribution');
    grid on;
    
    % Deflection vs Load
    load_range = linspace(0, W*2, 50);
    deflection_vs_load = zeros(size(load_range));
    for i = 1:length(load_range)
        deflection_vs_load(i) = (load_range(i) * L^3) / (48 * E * I) * 1000;
    end
    
    subplot(1,3,3);
    plot(load_range, deflection_vs_load, 'r-', 'LineWidth', 2);
    xlabel('Load (N)');
    ylabel('Max Deflection (mm)');
    title('Deflection vs Load');
    grid on;
    
    sgtitle(sprintf('Beam Analysis - %s Beam, %s Material', params.section_type, params.material_name));
    
    % Store results
    results = params;
    results.max_stress = sigma_max / 1e6;
    results.max_deflection = delta_max;
    results.safety_status = safety_status;
    results.safety_message = sprintf('Stress = %.2f MPa (Allowable: %.0f MPa) - %s', ...
        sigma_max/1e6, allowable_stress/1e6, ternary(safety_status, 'SAFE', 'OVERSTRESSED'));
    
    % Display results
    fprintf('\n--- BEAM ANALYSIS RESULTS ---\n');
    fprintf('Maximum Stress: %.2f MPa\n', sigma_max/1e6);
    fprintf('Maximum Deflection: %.2f mm\n', delta_max*1000);
    fprintf('Safety Status: %s\n', results.safety_message);
end

function results = run_flow_analysis(params)
    % Extract parameters
    D = params.D;
    L = params.L;
    mu = params.mu;
    rho = params.rho;
    V = params.V;
    
    % Calculations
    A = pi * (D/2)^2;
    Re = (rho * V * D) / mu;
    
    if Re < 2000
        flow_type = 'Laminar';
        pressure_drop = (128 * mu * L * V * A) / (pi * D^4);
    elseif Re < 4000
        flow_type = 'Transitional';
        f = 0.316 / Re^0.25;
        pressure_drop = f * (L/D) * (rho * V^2 / 2);
    else
        flow_type = 'Turbulent';
        f = 0.316 / Re^0.25;
        pressure_drop = f * (L/D) * (rho * V^2 / 2);
    end
    
    % Generate plots
    figure('Name', 'Fluid Flow Analysis', 'Position', [100, 100, 1200, 400]);
    
    % Pressure drop vs Flow rate
    flow_rate_range = linspace(0.001, 0.05, 50);
    pressure_drop_range = zeros(size(flow_rate_range));
    
    for i = 1:length(flow_rate_range)
        Q = flow_rate_range(i);
        V_i = Q / A;
        Re_i = (rho * V_i * D) / mu;
        
        if Re_i < 2000
            pressure_drop_range(i) = (128 * mu * L * Q) / (pi * D^4);
        else
            f_i = 0.316 / Re_i^0.25;
            pressure_drop_range(i) = f_i * (L/D) * (rho * V_i^2 / 2);
        end
    end
    
    subplot(1,3,1);
    plot(flow_rate_range*1000, pressure_drop_range, 'b-', 'LineWidth', 2);
    xlabel('Flow Rate (L/s)');
    ylabel('Pressure Drop (Pa)');
    title('Pressure Drop vs Flow Rate');
    grid on;
    
    % Reynolds number vs Flow rate
    Re_range = zeros(size(flow_rate_range));
    for i = 1:length(flow_rate_range)
        Q = flow_rate_range(i);
        V_i = Q / A;
        Re_range(i) = (rho * V_i * D) / mu;
    end
    
    subplot(1,3,2);
    plot(flow_rate_range*1000, Re_range, 'g-', 'LineWidth', 2);
    xlabel('Flow Rate (L/s)');
    ylabel('Reynolds Number');
    title('Reynolds Number vs Flow Rate');
    grid on;
    hold on;
    yline(2000, 'r--', 'Laminar Limit');
    yline(4000, 'r--', 'Turbulent Start');
    
    % Velocity profile
    r = linspace(0, D/2, 100);
    if Re < 2000
        v_profile = 2 * V * (1 - (2*r/D).^2);
    else
        v_profile = V * (1 - (2*r/D)).^(1/7);
    end
    
    subplot(1,3,3);
    plot(v_profile, r*1000, 'r-', 'LineWidth', 2);
    xlabel('Velocity (m/s)');
    ylabel('Radial Position (mm)');
    title(sprintf('Velocity Profile - %s Flow', flow_type));
    grid on;
    
    sgtitle(sprintf('Fluid Flow Analysis - %s in %.1fmm Pipe', params.fluid_name, D*1000));
    
    % Store results
    results = params;
    results.Re = Re;
    results.flow_type = flow_type;
    results.pressure_drop = pressure_drop;
    
    % Display results
    fprintf('\n--- FLOW ANALYSIS RESULTS ---\n');
    fprintf('Reynolds Number: %.0f\n', Re);
    fprintf('Flow Type: %s\n', flow_type);
    fprintf('Pressure Drop: %.2f Pa\n', pressure_drop);
end

function results = run_pid_analysis(params)
    % Extract parameters
    Kp = params.Kp;
    Ki = params.Ki;
    Kd = params.Kd;
    setpoint = params.setpoint;
    disturbance = params.disturbance;
    disturbance_time = params.disturbance_time;
    
    % System parameters
    K = 1.5;
    tau = 2.0;
    
    % Simulation
    dt = 0.01;
    t_sim = 30;
    t = 0:dt:t_sim;
    n = length(t);
    
    % Initialize
    y = zeros(1, n);
    e = zeros(1, n);
    u = zeros(1, n);
    integral = 0;
    prev_error = 0;
    y(1) = 0;
    
    % Simulation loop
    for k = 2:n
        current_time = t(k);
        
        if current_time >= disturbance_time
            current_setpoint = setpoint + disturbance;
        else
            current_setpoint = setpoint;
        end
        
        e(k) = current_setpoint - y(k-1);
        integral = integral + e(k) * dt;
        derivative = (e(k) - prev_error) / dt;
        u(k) = Kp * e(k) + Ki * integral + Kd * derivative;
        
        y(k) = y(k-1) + (dt/tau) * (K * u(k) - y(k-1));
        
        prev_error = e(k);
    end
    
    % Calculate metrics
    settling_time = calculate_settling_time(t, y, setpoint, 0.02);
    overshoot = max(0, (max(y) - setpoint) / setpoint * 100);
    
    % Plot
    figure('Name', 'PID Control Analysis', 'Position', [100, 100, 800, 600]);
    
    subplot(2,1,1);
    plot(t, y, 'b-', 'LineWidth', 2); hold on;
    plot(t, ones(size(t))*setpoint, 'k--', 'LineWidth', 1);
    plot(t, ones(size(t))*(setpoint + disturbance), 'k:', 'LineWidth', 1);
    xlabel('Time (s)');
    ylabel('Flow Rate (m³/s)');
    title(sprintf('PID Controller Response (Kp=%.2f, Ki=%.2f, Kd=%.2f)', Kp, Ki, Kd));
    legend('System Response', 'Setpoint', 'Disturbed Setpoint', 'Location', 'southeast');
    grid on;
    
    subplot(2,1,2);
    plot(t, u, 'r-', 'LineWidth', 2);
    xlabel('Time (s)');
    ylabel('Control Effort');
    title('Control Signal');
    grid on;
    
    sgtitle('PID Control System Simulation');
    
    % Store results
    results = params;
    results.t = t;
    results.y = y;
    results.overshoot = overshoot;
    results.settling_time = settling_time;
    
    % Display results
    fprintf('\n--- PID CONTROL RESULTS ---\n');
    fprintf('Overshoot: %.2f%%\n', overshoot);
    fprintf('Settling Time: %.2f s\n', settling_time);
end

function results = run_prediction(beam_results, flow_results, pid_results)
    % Define thresholds
    stress_threshold = beam_results.allowable_stress / 1e6 * 0.8;
    pressure_threshold = 5000;
    
    % Calculate risks
    stress_risk = min(100, (beam_results.max_stress / stress_threshold) * 100);
    pressure_risk = min(100, (flow_results.pressure_drop / pressure_threshold) * 100);
    
    if isfield(pid_results, 'overshoot')
        flow_risk = min(100, pid_results.overshoot * 2);
    else
        flow_risk = 50;
    end
    
    % Overall risk
    overall_risk = (stress_risk * 0.5 + pressure_risk * 0.3 + flow_risk * 0.2);
    
    % Determine risk level
    if overall_risk < 30
        risk_level = 'LOW';
        warning = 'SAFE - System operating normally';
        color = 'green';
    elseif overall_risk < 60
        risk_level = 'MEDIUM';
        warning = 'CAUTION - Monitor system parameters';
        color = 'yellow';
    elseif overall_risk < 85
        risk_level = 'HIGH';
        warning = 'WARNING - Unsafe conditions detected!';
        color = 'orange';
    else
        risk_level = 'CRITICAL';
        warning = 'CRITICAL ALERT - Immediate action required!';
        color = 'red';
    end
    
    % Generate recommendations
    recommendations = {};
    if stress_risk > 70
        recommendations{end+1} = 'Reduce structural load on beam';
    end
    if pressure_risk > 70
        recommendations{end+1} = 'Check for pipe blockages or reduce flow rate';
    end
    if flow_risk > 60
        recommendations{end+1} = 'Retune PID controller to reduce overshoot';
    end
    
    if isempty(recommendations)
        recommendations{1} = 'System operating within safe parameters';
    end
    
    % Plot prediction results
    figure('Name', 'Prediction Results', 'Position', [100, 100, 800, 400]);
    
    % Risk gauge
    subplot(1,2,1);
    theta = linspace(0, pi, 100);
    r = 0.8;
    x = r * cos(theta);
    y = r * sin(theta);
    fill(x, y, [0.9, 0.9, 0.9]); hold on;
    plot([0, 0], [0, r], 'k-', 'LineWidth', 2);
    
    angle = overall_risk / 100 * pi;
    x_needle = [0, 0.6 * cos(angle)];
    y_needle = [0, 0.6 * sin(angle)];
    plot(x_needle, y_needle, 'r-', 'LineWidth', 3);
    
    text(0, 0.2, sprintf('%.0f%%', overall_risk), 'HorizontalAlignment', 'center', ...
        'FontSize', 14, 'FontWeight', 'bold');
    title('Overall Risk Level');
    axis equal;
    xlim([-1, 1]);
    ylim([0, 1]);
    set(gca, 'XTick', [], 'YTick', []);
    
    % Risk breakdown
    subplot(1,2,2);
    risk_categories = {'Stress', 'Pressure', 'Flow'};
    risk_values = [stress_risk, pressure_risk, flow_risk];
    bar(risk_values);
    set(gca, 'XTickLabel', risk_categories);
    ylabel('Risk Score (%)');
    title('Risk Breakdown');
    ylim([0, 100]);
    grid on;
    
    sgtitle(sprintf('Prediction Results - %s RISK', risk_level));
    
    % Store results
    results.overall_risk = overall_risk;
    results.risk_level = risk_level;
    results.warning = warning;
    results.recommendations = recommendations;
    
    % Display results
    fprintf('\n--- PREDICTION RESULTS ---\n');
    fprintf('Overall Risk: %.1f%% (%s)\n', overall_risk, risk_level);
    fprintf('Warning: %s\n', warning);
    fprintf('Recommendations:\n');
    for i = 1:length(recommendations)
        fprintf('  • %s\n', recommendations{i});
    end
end

function ts = calculate_settling_time(t, y, setpoint, tolerance)
    final_value = setpoint;
    band = tolerance * abs(final_value);
    
    idx = find(abs(y - final_value) <= band, 1, 'first');
    
    if isempty(idx)
        ts = t(end);
    else
        if all(abs(y(idx:end) - final_value) <= band)
            ts = t(idx);
        else
            ts = t(end);
        end
    end
end

function display_results_summary(beam_results, flow_results, pid_results, prediction_results)
    fprintf('\n========================================\n');
    fprintf('SYSTEM SUMMARY\n');
    fprintf('========================================\n');
    
    if exist('beam_results', 'var') && isstruct(beam_results)
        fprintf('\nBEAM ANALYSIS:\n');
        fprintf('  Material: %s\n', beam_results.material_name);
        fprintf('  Max Stress: %.2f MPa\n', beam_results.max_stress);
        fprintf('  Max Deflection: %.2f mm\n', beam_results.max_deflection*1000);
        fprintf('  Status: %s\n', beam_results.safety_message);
    end
    
    if exist('flow_results', 'var') && isstruct(flow_results)
        fprintf('\nFLOW ANALYSIS:\n');
        fprintf('  Fluid: %s\n', flow_results.fluid_name);
        fprintf('  Flow Type: %s\n', flow_results.flow_type);
        fprintf('  Pressure Drop: %.2f Pa\n', flow_results.pressure_drop);
    end
    
    if exist('pid_results', 'var') && isstruct(pid_results) && isfield(pid_results, 'overshoot')
        fprintf('\nPID CONTROL:\n');
        fprintf('  Gains: Kp=%.2f, Ki=%.2f, Kd=%.2f\n', pid_results.Kp, pid_results.Ki, pid_results.Kd);
        fprintf('  Overshoot: %.2f%%\n', pid_results.overshoot);
        fprintf('  Settling Time: %.2f s\n', pid_results.settling_time);
    end
    
    if exist('prediction_results', 'var') && isstruct(prediction_results)
        fprintf('\nPREDICTION:\n');
        fprintf('  Risk Level: %s\n', prediction_results.risk_level);
        fprintf('  Status: %s\n', prediction_results.warning);
    end
    
    fprintf('\n========================================\n');
end

function result = ternary(condition, true_val, false_val)
    if condition
        result = true_val;
    else
        result = false_val;
    end
end