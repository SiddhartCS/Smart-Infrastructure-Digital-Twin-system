function results = beam_analysis()
% BEAM_ANALYSIS - Computes stress and deflection of a beam under load
% Uses simplified beam theory (Euler-Bernoulli)

%% Input Parameters
L = 5.0;           % Beam length (m)
W = 10000;         % Load at center (N)
E = 200e9;         % Young's Modulus for steel (Pa)
I = 8.33e-6;       % Moment of Inertia for rectangular beam (m^4)
b = 0.1;           % Beam width (m)
h = 0.2;           % Beam height (m)
allowable_stress = 250e6;  % Allowable stress for steel (Pa)

%% Calculations
% Bending moment at center (simply supported beam with point load)
M_max = (W * L) / 4;  % N-m

% Bending stress
sigma_max = (M_max * (h/2)) / I;  % Pa

% Maximum deflection at center
delta_max = (W * L^3) / (48 * E * I);  % m

% Safety check
safety_status = sigma_max < allowable_stress;

%% Generate data for plotting
% Stress vs Load analysis
load_range = linspace(0, 20000, 50);  % N
stress_vs_load = zeros(size(load_range));
deflection_vs_load = zeros(size(load_range));

for i = 1:length(load_range)
    M = (load_range(i) * L) / 4;
    stress_vs_load(i) = (M * (h/2)) / I / 1e6;  % MPa
    deflection_vs_load(i) = (load_range(i) * L^3) / (48 * E * I) * 1000;  % mm
end

% Deflection along beam length
x = linspace(0, L, 100);
deflection_along_beam = zeros(size(x));

for i = 1:length(x)
    if x(i) <= L/2
        deflection_along_beam(i) = (W * x(i) / (48 * E * I)) * (3*L^2 - 4*x(i)^2);
    else
        deflection_along_beam(i) = (W * (L-x(i)) / (48 * E * I)) * (3*L^2 - 4*(L-x(i))^2);
    end
end
deflection_along_beam = deflection_along_beam * 1000;  % Convert to mm

%% Plot results
figure('Name', 'Beam Structural Analysis', 'Position', [100, 100, 1200, 400]);

% Subplot 1: Stress vs Load
subplot(1,3,1);
plot(load_range, stress_vs_load, 'b-', 'LineWidth', 2);
xlabel('Load (N)');
ylabel('Maximum Bending Stress (MPa)');
title('Stress vs Load');
grid on;
hold on;
yline(allowable_stress/1e6, 'r--', 'Allowable Stress', 'LineWidth', 1.5);
legend('Stress', 'Allowable', 'Location', 'northwest');

% Subplot 2: Deflection vs Length
subplot(1,3,2);
plot(x, deflection_along_beam, 'g-', 'LineWidth', 2);
xlabel('Position along beam (m)');
ylabel('Deflection (mm)');
title('Deflection Distribution');
grid on;
[max_deflection, idx] = max(abs(deflection_along_beam));
hold on;
plot(x(idx), max_deflection, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
text(x(idx), max_deflection, sprintf('Max: %.2f mm', max_deflection), ...
    'VerticalAlignment', 'bottom');

% Subplot 3: Deflection vs Load
subplot(1,3,3);
plot(load_range, deflection_vs_load, 'r-', 'LineWidth', 2);
xlabel('Load (N)');
ylabel('Maximum Deflection (mm)');
title('Deflection vs Load');
grid on;

sgtitle('Beam Structural Analysis Results');

%% Store results
results.L = L;
results.W = W;
results.E = E;
results.I = I;
results.max_stress = sigma_max / 1e6;  % MPa
results.max_deflection = delta_max;     % m
results.safety_status = safety_status;
results.safety_message = sprintf('Stress = %.2f MPa (Allowable: %.0f MPa) - %s', ...
    sigma_max/1e6, allowable_stress/1e6, ...
    ternary(safety_status, 'SAFE', 'OVERSTRESSED'));
results.allowable_stress = allowable_stress;

fprintf('  Beam Length: %.1f m\n', L);
fprintf('  Applied Load: %.0f N\n', W);
fprintf('  Max Stress: %.2f MPa\n', sigma_max/1e6);
fprintf('  Max Deflection: %.2f mm\n', delta_max*1000);
fprintf('  Safety Status: %s\n', results.safety_message);
end

function result = ternary(condition, true_val, false_val)
    if condition
        result = true_val;
    else
        result = false_val;
    end
end