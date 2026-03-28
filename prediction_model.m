function results = prediction_model(beam_results, flow_results, pid_results)
% PREDICTION_MODEL - Predicts unsafe conditions using threshold-based rules

%% Define safety thresholds
stress_threshold_high = 200;    % MPa (80% of allowable 250MPa)
stress_threshold_critical = 225; % MPa (90% of allowable)
pressure_threshold_high = 5000;  % Pa
flow_variation_threshold = 0.3;  % 30% variation

%% Extract current values
current_stress = beam_results.max_stress;  % MPa
current_pressure = flow_results.pressure_drop;  % Pa
current_flow = pid_results.y_PID(end);  % Final flow rate after control

%% Calculate risk scores (0-100 scale)
% Stress risk
if current_stress < stress_threshold_high
    stress_risk = 0;
elseif current_stress < stress_threshold_critical
    stress_risk = 50 + (current_stress - stress_threshold_high) / ...
        (stress_threshold_critical - stress_threshold_high) * 40;
else
    stress_risk = 90 + (current_stress - stress_threshold_critical) / ...
        (beam_results.allowable_stress/1e6 - stress_threshold_critical) * 10;
end
stress_risk = min(100, max(0, stress_risk));

% Pressure risk
pressure_threshold_high = 5000;
if current_pressure < pressure_threshold_high
    pressure_risk = current_pressure / pressure_threshold_high * 50;
else
    pressure_risk = 50 + (current_pressure - pressure_threshold_high) / ...
        (pressure_threshold_high*2) * 50;
end
pressure_risk = min(100, max(0, pressure_risk));

% Flow stability risk (check overshoot and settling)
if pid_results.overshoot_PID > 20
    overshoot_risk = 80;
elseif pid_results.overshoot_PID > 10
    overshoot_risk = 50;
else
    overshoot_risk = 20;
end

if pid_results.settling_time_PID > 10
    settling_risk = 70;
elseif pid_results.settling_time_PID > 5
    settling_risk = 40;
else
    settling_risk = 20;
end

flow_risk = (overshoot_risk + settling_risk) / 2;

%% Overall risk assessment
overall_risk = (stress_risk * 0.5 + pressure_risk * 0.3 + flow_risk * 0.2);

% Determine risk level and warning
if overall_risk < 30
    risk_level = 'LOW';
    warning_message = 'SAFE - System operating normally';
    color = 'green';
elseif overall_risk < 60
    risk_level = 'MEDIUM';
    warning_message = 'CAUTION - Monitor system parameters';
    color = 'yellow';
elseif overall_risk < 85
    risk_level = 'HIGH';
    warning_message = 'WARNING - Unsafe conditions detected!';
    color = 'orange';
else
    risk_level = 'CRITICAL';
    warning_message = 'CRITICAL ALERT - Immediate action required!';
    color = 'red';
end

%% Generate specific recommendations
recommendations = {};
if stress_risk > 70
    recommendations{end+1} = '✓ Reduce structural load on beam';
end
if pressure_risk > 70
    recommendations{end+1} = '✓ Check for pipe blockages or reduce flow rate';
end
if overshoot_risk > 60
    recommendations{end+1} = '✓ Retune PID controller to reduce overshoot';
end
if settling_risk > 60
    recommendations{end+1} = '✓ Adjust PID gains for faster settling';
end

if isempty(recommendations)
    recommendations{1} = '✓ System operating within safe parameters';
end

%% Visualization
figure('Name', 'Prediction System Analysis', 'Position', [100, 100, 1000, 600]);

% Risk gauge
subplot(2,2,1);
theta = linspace(0, pi, 100);
r = 0.8;
x = r * cos(theta);
y = r * sin(theta);
fill(x, y, [0.9, 0.9, 0.9]); hold on;
plot([0, 0], [0, r], 'k-', 'LineWidth', 2);

% Gauge needle
angle = overall_risk / 100 * pi;
x_needle = [0, 0.6 * cos(angle)];
y_needle = [0, 0.6 * sin(angle)];
plot(x_needle, y_needle, 'r-', 'LineWidth', 3);

% Gauge text
text(0, 0.2, sprintf('%.0f%%', overall_risk), 'HorizontalAlignment', 'center', ...
    'FontSize', 14, 'FontWeight', 'bold');
title('Overall Risk Level');
axis equal;
xlim([-1, 1]);
ylim([0, 1]);
set(gca, 'XTick', [], 'YTick', []);
grid off;

% Risk breakdown
subplot(2,2,2);
risk_categories = {'Stress', 'Pressure', 'Flow Stability'};
risk_values = [stress_risk, pressure_risk, flow_risk];
bar(risk_values, 'FaceColor', [0.5, 0.5, 0.5]);
set(gca, 'XTickLabel', risk_categories);
ylabel('Risk Score (%)');
title('Risk Breakdown by Category');
ylim([0, 100]);
grid on;

% Color bars based on risk levels
for i = 1:3
    if risk_values(i) > 70
        color = 'r';
    elseif risk_values(i) > 40
        color = 'y';
    else
        color = 'g';
    end
    h = bar(i, risk_values(i), 'FaceColor', color);
    hold on;
end
hold off;

% System status
subplot(2,2,3);
text(0.1, 0.8, 'SYSTEM STATUS:', 'FontSize', 12, 'FontWeight', 'bold');
text(0.1, 0.6, warning_message, 'FontSize', 12, 'Color', color);
text(0.1, 0.4, sprintf('Risk Level: %s', risk_level), 'FontSize', 11);
text(0.1, 0.2, sprintf('Stress: %.1f MPa (%.0f%% risk)', current_stress, stress_risk), 'FontSize', 10);
text(0.1, 0.05, sprintf('Pressure: %.0f Pa (%.0f%% risk)', current_pressure, pressure_risk), 'FontSize', 10);
axis off;
title('System Status');

% Recommendations
subplot(2,2,4);
text(0.1, 0.9, 'RECOMMENDATIONS:', 'FontSize', 12, 'FontWeight', 'bold');
y_pos = 0.75;
for i = 1:length(recommendations)
    text(0.1, y_pos, recommendations{i}, 'FontSize', 10);
    y_pos = y_pos - 0.1;
end
axis off;
title('Action Items');

sgtitle('Infrastructure Prediction System');

%% Store results
results.overall_risk = overall_risk;
results.risk_level = risk_level;
results.warning = warning_message;
results.stress_risk = stress_risk;
results.pressure_risk = pressure_risk;
results.flow_risk = flow_risk;
results.recommendations = recommendations;
results.current_stress = current_stress;
results.current_pressure = current_pressure;
results.current_flow = current_flow;

fprintf('  Overall Risk Score: %.1f%%\n', overall_risk);
fprintf('  Risk Level: %s\n', risk_level);
fprintf('  %s\n', warning_message);
fprintf('  Recommendations:\n');
for i = 1:length(recommendations)
    fprintf('    %s\n', recommendations{i});
end
end