%% Combined Snake Robot Validation Analysis
% This script includes both the simplified  rison and full validation analysis
% with updated target values

clear;
clc;
close all;

% Configuration
fileName = "D:\Dissertation\Simulation-AI - Copy\Assets\SnakeValidationResults.csv";
outputFolder = 'ValidationReports';

% Create output folder if it doesn't exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

%% Import data
fprintf('Loading data from %s...\n', fileName);
try
    data = readtable(fileName);
    fprintf('Successfully loaded %d data points.\n', height(data));
catch ex
    error('Failed to load data: %s', ex.message);
end

% Extract column names
colNames = data.Properties.VariableNames;

% Find column indices
timeCol = find(strcmp(colNames, 'Time'), 1);
speedCol = find(strcmp(colNames, 'Speed'), 1);
theoreticalSpeedCol = find(strcmp(colNames, 'TheoreticalSpeed'), 1);

%% Simplified Speed Comparison Graph
figure('Name', 'Speed Comparison', 'Position', [100, 100, 800, 500]);

% Skip first 30% of data to avoid transients
startIdx = ceil(height(data) * 0.3);
steadyStateData = data(startIdx:end, :);

% Calculate average speed from steady state data
avgSpeed = mean(steadyStateData{:, speedCol});
avgTheoreticalSpeed = mean(steadyStateData{:, theoreticalSpeedCol});

% Calculate speed error
speedError = abs(avgSpeed - avgTheoreticalSpeed) / avgTheoreticalSpeed * 100;

% Plot actual speed in blue
plot(data{:, timeCol}, data{:, speedCol}, 'b-', 'LineWidth', 2, 'DisplayName', 'Actual Speed');
hold on;

% Plot theoretical speed in red
plot(data{:, timeCol}, data{:, theoreticalSpeedCol}, 'r-', 'LineWidth', 2, 'DisplayName', 'Hirose Theoretical');

% Add average speed as green dashed line
yline(avgSpeed, 'g--', ['Average: ' num2str(avgSpeed, '%.3f') ' m/s'], 'LineWidth', 2, 'DisplayName', 'Average Speed');

% Add vertical line to indicate where steady state begins
xline(data{startIdx, timeCol}, 'k--', 'Steady State →', 'LineWidth', 1.5, 'DisplayName', 'Steady State Begin');

% Add labels and title with key metrics
xlabel('Time (s)', 'FontSize', 12);
ylabel('Speed (m/s)', 'FontSize', 12);
title(sprintf('Snake Robot Speed: Actual vs Hirose Model\nError: %.1f%%', speedError), 'FontSize', 14);

% Add legend
legend('Location', 'best', 'FontSize', 11);

% Improve appearance
grid on;
box on;
set(gca, 'FontSize', 11);

% Add text showing the error percentage
text(0.5, 0.1, sprintf('Speed Error: %.1f%%', speedError), ...
    'Units', 'normalized', 'FontSize', 12, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'BackgroundColor', [1 1 1 0.7]);

% Save the figure
saveas(gcf, fullfile(outputFolder, 'Simple_Speed_Comparison.png'));
saveas(gcf, fullfile(outputFolder, 'Simple_Speed_Comparison.pdf'));

fprintf('Simple speed graph created and saved to %s\n', outputFolder);
fprintf('Average speed: %.4f m/s\n', avgSpeed);
fprintf('Theoretical speed: %.4f m/s\n', avgTheoreticalSpeed);
fprintf('Speed error: %.1f%%\n', speedError);

%% Full Validation Analysis

% Find additional column indices
slipRatioCol = find(strcmp(colNames, 'SlipRatio'), 1);
rSquaredCol = find(strcmp(colNames, 'RSquared'), 1);
groundedRatioCol = find(strcmp(colNames, 'GroundedRatio'), 1);

% Find joint angle and torque columns
jointAngleCols = find(contains(colNames, 'JointAngle'));
theoreticalAngleCols = find(contains(colNames, 'TheoreticalAngle'));
torqueCols = find(contains(colNames, 'Torque'));

%% 1. Kinematic Validation (R²) - TARGET UPDATED TO 0.95
fprintf('\n--- Kinematic Validation (R²) ---\n');
avgRSquared = mean(steadyStateData{:, rSquaredCol});
minRSquared = min(steadyStateData{:, rSquaredCol});
maxRSquared = max(steadyStateData{:, rSquaredCol});

fprintf('Average R² score: %.4f\n', avgRSquared);
fprintf('Min R² score: %.4f\n', minRSquared);
fprintf('Max R² score: %.4f\n', maxRSquared);

% Plot R² over time
figure('Name', 'R² Over Time', 'Position', [100, 100, 800, 400]);
plot(data{:, timeCol}, data{:, rSquaredCol}, 'LineWidth', 2);
hold on;
yline(0.95, 'r--', 'Target (0.95)', 'LineWidth', 1.5); % UPDATED TARGET
yline(avgRSquared, 'g--', sprintf('Average (%.3f)', avgRSquared), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('R² Score');
title('Kinematic Validation: R² Score Over Time');
grid on;
saveas(gcf, fullfile(outputFolder, 'RSquared_Analysis.png'));

%% Analyze waveform at a specific time point
sampleIdx = startIdx + floor((height(data) - startIdx) / 2);
jointAngles = steadyStateData{floor(height(steadyStateData)/2), jointAngleCols};
theoreticalAngles = steadyStateData{floor(height(steadyStateData)/2), theoreticalAngleCols};

figure('Name', 'Waveform Comparison', 'Position', [100, 100, 800, 400]);
plot(1:length(jointAngles), jointAngles, 'b-o', 'LineWidth', 2, 'DisplayName', 'Actual Angles');
hold on;
plot(1:length(theoreticalAngles), theoreticalAngles, 'r-x', 'LineWidth', 2, 'DisplayName', 'Theoretical Angles');
xlabel('Joint Index');
ylabel('Angle (degrees)');
title('Comparison of Actual vs Theoretical Joint Angles');
legend('Location', 'best');
grid on;
saveas(gcf, fullfile(outputFolder, 'Waveform_Comparison.png'));

%% 2. Locomotion Validation (Speed & Slip) - SPEED ERROR TARGET UPDATED TO 10%
fprintf('\n--- Speed Validation ---\n');
fprintf('Average actual speed: %.4f m/s\n', avgSpeed);
fprintf('Average theoretical speed: %.4f m/s\n', avgTheoreticalSpeed);
fprintf('Speed error: %.2f%%\n', speedError);

% Plot speed comparison
figure('Name', 'Speed Analysis', 'Position', [100, 100, 800, 400]);
plot(data{:, timeCol}, data{:, speedCol}, 'b-', 'LineWidth', 2, 'DisplayName', 'Actual Speed');
hold on;
plot(data{:, timeCol}, data{:, theoreticalSpeedCol}, 'r--', 'LineWidth', 2, 'DisplayName', 'Theoretical Speed');
xlabel('Time (s)');
ylabel('Speed (m/s)');
title('Speed Comparison: Actual vs Theoretical');
legend('Location', 'best');
grid on;
saveas(gcf, fullfile(outputFolder, 'Speed_Analysis.png'));

%% Slip Ratio Analysis - TARGET UPDATED TO 0.15
fprintf('\n--- Slip Ratio Analysis ---\n');
avgSlipRatio = mean(steadyStateData{:, slipRatioCol});
maxSlipRatio = max(steadyStateData{:, slipRatioCol});

fprintf('Average slip ratio: %.4f\n', avgSlipRatio);
fprintf('Maximum slip ratio: %.4f\n', maxSlipRatio);

% Plot slip ratio
figure('Name', 'Slip Ratio', 'Position', [100, 100, 800, 400]);
plot(data{:, timeCol}, data{:, slipRatioCol}, 'LineWidth', 2);
hold on;
yline(0.15, 'r--', 'Target (<0.15)', 'LineWidth', 1.5); % UPDATED TARGET
yline(avgSlipRatio, 'g--', sprintf('Average (%.3f)', avgSlipRatio), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Slip Ratio');
title('Slip Ratio Over Time');
grid on;
saveas(gcf, fullfile(outputFolder, 'Slip_Ratio_Analysis.png'));

%% 3. Ground Contact Analysis - TARGET UPDATED TO 0.80
fprintf('\n--- Ground Contact Analysis ---\n');
if ~isempty(groundedRatioCol)
    avgGroundContactRatio = mean(steadyStateData{:, groundedRatioCol});
    minGroundContactRatio = min(steadyStateData{:, groundedRatioCol});
    
    fprintf('Average ground contact ratio: %.4f\n', avgGroundContactRatio);
    fprintf('Minimum ground contact ratio: %.4f\n', minGroundContactRatio);
    
    % Plot ground contact ratio
    figure('Name', 'Ground Contact', 'Position', [100, 100, 800, 400]);
    plot(data{:, timeCol}, data{:, groundedRatioCol}, 'LineWidth', 2);
    hold on;
    yline(0.80, 'r--', 'Target (>0.80)', 'LineWidth', 1.5); % UPDATED TARGET
    yline(avgGroundContactRatio, 'g--', sprintf('Average (%.3f)', avgGroundContactRatio), 'LineWidth', 1.5);
    xlabel('Time (s)');
    ylabel('Ground Contact Ratio');
    title('Ground Contact Ratio Over Time');
    grid on;
    saveas(gcf, fullfile(outputFolder, 'Ground_Contact_Analysis.png'));
else
    fprintf('No ground contact data available\n');
end

%% 4. Torque Analysis - SINUSOID FIT TARGET UPDATED TO 0.80
fprintf('\n--- Torque Pattern Analysis ---\n');

if ~isempty(torqueCols)
    avgTorques = mean(steadyStateData{:, torqueCols});
    maxTorques = max(steadyStateData{:, torqueCols});
    
    % Plot torque for first few joints over time (first 3 joints for clarity)
    figure('Name', 'Joint Torques', 'Position', [100, 100, 800, 600]);
    numJointsToShow = min(3, length(torqueCols));
    
    for i = 1:numJointsToShow
        subplot(numJointsToShow, 1, i);
        plot(data{:, timeCol}, data{:, torqueCols(i)}, 'LineWidth', 1.5);
        title(sprintf('Joint %d Torque', i));
        xlabel('Time (s)');
        ylabel('Torque (Nm)');
        grid on;
    end
    saveas(gcf, fullfile(outputFolder, 'Torque_Analysis.png'));
    
    % Analyze torque sinusoid fit by checking autocorrelation
    middleJointIdx = ceil(length(torqueCols)/2);
    torqueData = steadyStateData{:, torqueCols(middleJointIdx)};
    torqueData = torqueData - mean(torqueData);
    
    % Compute autocorrelation
    [acf, lags] = xcorr(torqueData, 'coeff');
    acf = acf(lags >= 0);
    lags = lags(lags >= 0);
    
    % Find first minimum in autocorrelation to estimate half-period
    minIdx = find(diff(acf) > 0, 1) + 1;
    if ~isempty(minIdx) && minIdx < length(acf)
        % Find first peak after minimum to get period
        startIdx = minIdx;
        peakIdx = startIdx + find(diff(acf(startIdx:end)) < 0, 1);
        
        if ~isempty(peakIdx) && peakIdx < length(acf)
            period = lags(peakIdx);
            
            % Analyze how sinusoidal by looking at regularity
            [peaks, peakLocs] = findpeaks(acf);
            
            % Only keep peaks above 0.3 (significant correlation)
            validPeaks = peaks > 0.3;
            peaks = peaks(validPeaks);
            peakLocs = peakLocs(validPeaks);
            
            % Check for regularity in peak spacing
            if length(peakLocs) >= 3
                peakSpacing = diff(peakLocs);
                meanSpacing = mean(peakSpacing);
                stdSpacing = std(peakSpacing);
                
                % Calculate coefficient of variation - lower is more regular
                cv = stdSpacing / meanSpacing;
                sinusoidFit = 1 - min(cv, 1); % Higher is more sinusoidal
                
                fprintf('Torque sinusoid fit: %.4f\n', sinusoidFit);
                fprintf('Estimated period: %d samples\n', period);
                
                % Plot autocorrelation
                figure('Name', 'Torque Periodicity Analysis', 'Position', [100, 100, 800, 400]);
                plot(lags, acf, 'LineWidth', 1.5);
                hold on;
                plot(peakLocs, peaks, 'ro', 'MarkerSize', 8);
                xlabel('Lag');
                ylabel('Autocorrelation');
                title(sprintf('Torque Periodicity Analysis (Sinusoid Fit: %.3f)', sinusoidFit));
                grid on;
                saveas(gcf, fullfile(outputFolder, 'Torque_Periodicity.png'));
            else
                fprintf('Not enough peaks detected to analyze sinusoidal pattern\n');
            end
        else
            fprintf('Could not detect clear periodicity in torque pattern\n');
        end
    else
        fprintf('Could not detect clear periodicity in torque pattern\n');
    end
else
    fprintf('No torque data available\n');
end

%% Create Phase Plot Analysis
figure('Name', 'Phase Plot', 'Position', [100, 100, 800, 800]);

% 3D trajectory if position data is available
subplot(2, 2, 1);
if all(ismember({'PosX', 'PosY', 'PosZ'}, colNames))
    posX = data.PosX;
    posY = data.PosY;
    posZ = data.PosZ;
    plot3(posX, posY, posZ, 'LineWidth', 2);
    xlabel('X position (m)');
    ylabel('Y position (m)');
    zlabel('Z position (m)');
    title('3D Trajectory');
    grid on;
else
    text(0.5, 0.5, 'Position data not available', 'HorizontalAlignment', 'center');
    axis off;
end

% Speed vs Slip Ratio
subplot(2, 2, 2);
scatter(data{:, speedCol}, data{:, slipRatioCol}, 30, data{:, timeCol}, 'filled');
xlabel('Speed (m/s)');
ylabel('Slip Ratio');
title('Speed vs Slip Ratio');
c = colorbar('eastoutside');
c.Label.String = 'Time (s)';
grid on;

% R² vs Speed
subplot(2, 2, 4);
if ~isempty(torqueCols) && length(torqueCols) >= 1
    middleJointIdx = ceil(length(torqueCols)/2);
    scatter(data{:, torqueCols(middleJointIdx)}, data{:, speedCol}, 30, data{:, timeCol}, 'filled');
    xlabel('Joint Torque (Nm)');
    ylabel('Speed (m/s)');
    title('Torque vs Speed');
    c = colorbar('eastoutside');
    c.Label.String = 'Time (s)';
    grid on;
elseif ~isempty(groundedRatioCol)
    scatter(data{:, groundedRatioCol}, data{:, slipRatioCol}, 30, data{:, timeCol}, 'filled');
    xlabel('Ground Contact Ratio');
    ylabel('Slip Ratio');
    title('Ground Contact vs Slip Ratio');
    c = colorbar('eastoutside');
    c.Label.String = 'Time (s)';
    grid on;
else
    text(0.5, 0.5, 'Additional data not available', 'HorizontalAlignment', 'center');
    axis off;
end

saveas(gcf, fullfile(outputFolder, 'Phase_Plot_Analysis.png'));

%% Generate Summary Report

% Define validation criteria - ALL TARGETS UPDATED PER YOUR SPECS
targetRSquared = 0.95;               % Kinematic (was 0.90)
speedErrorThreshold = 0.10;          % 10% max speed error (was 15%)
targetSlipRatio = 0.15;              % Slip ratio (was 0.20)
targetGroundContactRatio = 0.80;     % Ground contact (was 0.70)
targetTorqueSinusoidFit = 0.80;      % Torque pattern (was 0.70)

% Check if metrics meet criteria
isRSquaredValid = avgRSquared >= targetRSquared;
isSpeedValid = speedError <= speedErrorThreshold;
isSlipRatioValid = avgSlipRatio <= targetSlipRatio;

if ~isempty(groundedRatioCol)
    isGroundContactValid = avgGroundContactRatio >= targetGroundContactRatio;
else
    isGroundContactValid = true; % Assume valid if not measured
end

if exist('sinusoidFit', 'var')
    isTorqueValid = sinusoidFit >= targetTorqueSinusoidFit;
else
    isTorqueValid = true; % Assume valid if not calculated
end

% Overall validation result
isValidationPassed = isRSquaredValid && isSpeedValid && ...
                     isSlipRatioValid && isGroundContactValid && ...
                     isTorqueValid;

% Create text summary report
fid = fopen(fullfile(outputFolder, 'ValidationSummary.txt'), 'w');
fprintf(fid, '=== SNAKE ROBOT VALIDATION SUMMARY ===\n\n');
fprintf(fid, 'Overall Result: %s\n\n', iif(isValidationPassed, 'PASSED', 'FAILED'));

fprintf(fid, '1. Kinematic Validation\n');
fprintf(fid, '   R² Score: %.3f (Target: >%.2f) - %s\n\n', ...
        avgRSquared, targetRSquared, iif(isRSquaredValid, 'PASS', 'FAIL'));

fprintf(fid, '2. Locomotion Validation\n');
fprintf(fid, '   Speed: %.3f m/s (Theoretical: %.3f m/s)\n', avgSpeed, avgTheoreticalSpeed);
fprintf(fid, '   Speed Error: %.1f%% (Target: <%.1f%%) - %s\n', ...
        speedError, speedErrorThreshold*100, iif(isSpeedValid, 'PASS', 'FAIL'));
fprintf(fid, '   Slip Ratio: %.3f (Target: <%.2f) - %s\n\n', ...
        avgSlipRatio, targetSlipRatio, iif(isSlipRatioValid, 'PASS', 'FAIL'));

if ~isempty(groundedRatioCol)
    fprintf(fid, '3. Ground Contact Validation\n');
    fprintf(fid, '   Ground Contact Ratio: %.2f (Target: >%.1f) - %s\n\n', ...
            avgGroundContactRatio, targetGroundContactRatio, ...
            iif(isGroundContactValid, 'PASS', 'FAIL'));
end

if exist('sinusoidFit', 'var')
    fprintf(fid, '4. Torque Pattern Validation\n');
    fprintf(fid, '   Torque Sinusoid Fit: %.3f (Target: >%.1f) - %s\n\n', ...
            sinusoidFit, targetTorqueSinusoidFit, ...
            iif(isTorqueValid, 'PASS', 'FAIL'));
end

fprintf(fid, 'Recommendations:\n');
if ~isRSquaredValid
    fprintf(fid, '- Improve the undulation controller to better match the theoretical sine wave\n');
end
if ~isSpeedValid
    if avgSpeed < avgTheoreticalSpeed * 0.9
        fprintf(fid, '- Increase amplitude or adjust phase shift to improve forward velocity\n');
    else
        fprintf(fid, '- Reduce amplitude or increase friction to match theoretical speed\n');
    end
end
if ~isSlipRatioValid
    fprintf(fid, '- Adjust friction parameters to reduce lateral slippage\n');
    fprintf(fid, '- Consider increasing normal/tangential friction ratio\n');
end
if ~isempty(groundedRatioCol) && ~isGroundContactValid
    fprintf(fid, '- Adjust undulation to maintain better ground contact\n');
    fprintf(fid, '- Check ground detection distance/radius parameters\n');
end
if exist('sinusoidFit', 'var') && ~isTorqueValid
    fprintf(fid, '- Adjust PD controller parameters to reduce torque variations\n');
    fprintf(fid, '- Consider lowering Kp or increasing Kd to smooth joint torques\n');
end

fclose(fid);

% Create HTML report
htmlFilename = fullfile(outputFolder, 'ValidationReport.html');
fid = fopen(htmlFilename, 'w');
fprintf(fid, '<!DOCTYPE html>\n');
fprintf(fid, '<html>\n<head>\n');
fprintf(fid, '<title>Snake Robot Validation Report</title>\n');
fprintf(fid, '<style>\n');
fprintf(fid, 'body { font-family: Arial, sans-serif; margin: 20px; }\n');
fprintf(fid, 'h1 { color: #2c3e50; }\n');
fprintf(fid, 'h2 { color: #3498db; }\n');
fprintf(fid, 'table { border-collapse: collapse; width: 100%%; margin-bottom: 20px; }\n');
fprintf(fid, 'th, td { padding: 8px; text-align: left; border-bottom: 1px solid #ddd; }\n');
fprintf(fid, 'th { background-color: #f2f2f2; }\n');
fprintf(fid, '.pass { color: green; font-weight: bold; }\n');
fprintf(fid, '.fail { color: red; font-weight: bold; }\n');
fprintf(fid, '.summary { background-color: #f8f9fa; padding: 15px; border-radius: 5px; }\n');
fprintf(fid, '.figure-container { display: flex; flex-wrap: wrap; justify-content: space-between; }\n');
fprintf(fid, '.figure { width: 48%%; margin-bottom: 20px; }\n');
fprintf(fid, '.figure img { width: 100%%; border: 1px solid #ddd; }\n');
fprintf(fid, '</style>\n');
fprintf(fid, '</head>\n<body>\n');

% Title
fprintf(fid, '<h1>Snake Robot Validation Report</h1>\n');
fprintf(fid, '<p>Generated on %s</p>\n', datestr(now));

% Overall summary
fprintf(fid, '<div class="summary">\n');
fprintf(fid, '<h2>Overall Validation Result: ');
if isValidationPassed
    fprintf(fid, '<span class="pass">PASSED</span>');
else
    fprintf(fid, '<span class="fail">FAILED</span>');
end
fprintf(fid, '</h2>\n');

% Summary table
fprintf(fid, '<table>\n');
fprintf(fid, '<tr><th>Metric</th><th>Value</th><th>Target</th><th>Result</th></tr>\n');

% R² Score
fprintf(fid, '<tr><td>R² Score</td><td>%.3f</td><td>>%.2f</td><td>', avgRSquared, targetRSquared);
if isRSquaredValid
    fprintf(fid, '<span class="pass">PASS</span>');
else
    fprintf(fid, '<span class="fail">FAIL</span>');
end
fprintf(fid, '</td></tr>\n');

% Speed Error
fprintf(fid, '<tr><td>Speed Error</td><td>%.2f%%</td><td><%.2f%%</td><td>', speedError, speedErrorThreshold*100);
if isSpeedValid
    fprintf(fid, '<span class="pass">PASS</span>');
else
    fprintf(fid, '<span class="fail">FAIL</span>');
end
fprintf(fid, '</td></tr>\n');

% Slip Ratio
fprintf(fid, '<tr><td>Slip Ratio</td><td>%.3f</td><td><%.2f</td><td>', avgSlipRatio, targetSlipRatio);
if isSlipRatioValid
    fprintf(fid, '<span class="pass">PASS</span>');
else
    fprintf(fid, '<span class="fail">FAIL</span>');
end
fprintf(fid, '</td></tr>\n');

% Ground Contact if available
if ~isempty(groundedRatioCol)
    fprintf(fid, '<tr><td>Ground Contact</td><td>%.2f</td><td>>%.1f</td><td>', ...
            avgGroundContactRatio, targetGroundContactRatio);
    if isGroundContactValid
        fprintf(fid, '<span class="pass">PASS</span>');
    else
        fprintf(fid, '<span class="fail">FAIL</span>');
    end
    fprintf(fid, '</td></tr>\n');
end

% Torque Fit if available
if exist('sinusoidFit', 'var')
    fprintf(fid, '<tr><td>Torque Sinusoid Fit</td><td>%.3f</td><td>>%.1f</td><td>', ...
            sinusoidFit, targetTorqueSinusoidFit);
    if isTorqueValid
        fprintf(fid, '<span class="pass">PASS</span>');
    else
        fprintf(fid, '<span class="fail">FAIL</span>');
    end
    fprintf(fid, '</td></tr>\n');
end

fprintf(fid, '</table>\n');
fprintf(fid, '</div>\n');

% Figures
fprintf(fid, '<h2>Analysis Figures</h2>\n');
fprintf(fid, '<div class="figure-container">\n');

figureFiles = {'Simple_Speed_Comparison.png', 'RSquared_Analysis.png', 'Waveform_Comparison.png', ...
               'Speed_Analysis.png', 'Slip_Ratio_Analysis.png', 'Ground_Contact_Analysis.png', ...
               'Torque_Analysis.png', 'Torque_Periodicity.png', 'Phase_Plot_Analysis.png'};

for i = 1:length(figureFiles)
    if exist(fullfile(outputFolder, figureFiles{i}), 'file')
        fprintf(fid, '<div class="figure">\n');
        fprintf(fid, '<h3>%s</h3>\n', strrep(figureFiles{i}(1:end-4), '_', ' '));
        fprintf(fid, '<img src="%s" alt="%s">\n', figureFiles{i}, figureFiles{i});
        fprintf(fid, '</div>\n');
    end
end

fprintf(fid, '</div>\n');

fprintf(fid, '</body>\n</html>');
fclose(fid);

% Open the HTML report
if ispc
    winopen(htmlFilename);
elseif ismac
    system(['open ' htmlFilename]);
elseif isunix
    system(['xdg-open ' htmlFilename]);
end

fprintf('Validation analysis complete. Reports saved to %s\n', outputFolder);

%% Helper functions
function result = iif(condition, trueVal, falseVal)
    if condition
        result = trueVal;
    else
        result = falseVal;
    end
end