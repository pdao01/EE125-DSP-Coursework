clear
clc

%FILTERDESIGN%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Define a frequency vector containing L equispaced 
% samples wk spanning the interval [0, 2π)
Fs = 5000;
L = 41;
Fc = 750;
w_k = linspace(0,2*pi,L+1);
w_k(end) = [];

% Convert the frequency vector from radians to Hertz 
% using the sample rate Fs given
F = (w_k/(2*pi)) * Fs;

% Set up a vector Hmag with the desired magnitude 
% response and plot Hmag vs. F as a stem plot
F_wrapped = F;
F_wrapped(F >= Fs/2) = F_wrapped(F >= Fs/2) - Fs;
Hmag = double(abs(F_wrapped) < Fc);

figure;
stem(F, Hmag, "filled");
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Low-Pass Filter Magnitude Response');
grid on;

% Create vector H_phase, of which when multiplied with 
% Hmag, will delay the filter to make it causal and 
% symmetric about its midpoint
nd = (L - 1)/2;
Hphase = exp(-1j*nd*w_k); 

% create the complex-valued frequency response 
% H = Hmag . ∗ Hphase
H = Hmag .* Hphase;

%Test Code
function tf = isDFTconjsymmetric(X)
tf = all(isapprox(X(2:end),conj(X(end:-1:2)),"tight"));
end
tf = isDFTconjsymmetric(H)

%Use ifft command to create two filters
h = ifft(H,L);
h = real(h);

% Plot the values of h(n)
figure;
stem(0:L-1, h, "filled");
xlabel('Sample Index');
ylabel('Amplitude');
title('Low-Pass Filter Impulse Response');
grid on;

% Take the inverse transform of only the 
% magnitude vector and plot
hmag = ifft(Hmag, L);
figure;
stem(0:L-1, hmag, "filled");
xlabel('Sample Index');
ylabel('Amplitude');
title('Zero-Phase Low-Pass Filter Impulse Response');
grid on;

%Designing a filter with finer sampling grid in frequency%%%%%%%%
% w_fine = linspace(0, 2*pi, 2048);
% H_fine = interp1([w_k, 2*pi], [H, H(1)], w_fine);
% F_fine = (w_fine/(2*pi)) * Fs;

[H_fine, w_fine] = freqz(h, 1, 2048);
F_fine = (w_fine/(2*pi)) * Fs;

% Magnitude response
figure;
plot(F_fine, abs(H_fine), 'LineWidth', 1.5);
hold on;
xline(Fc, 'r--');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Low-Pass Filter Magnitude Response (Fine Grid)');
grid on;

% Phase response
figure;
plot(F_fine, unwrap(angle(H_fine)), 'LineWidth', 1.5);
hold on;
xline(Fc, 'r--');
xlabel('Frequency (Hz)');
ylabel('Phase (radians)');
title('Low-Pass Filter Phase Response (Fine Grid)');
grid on;


%EFFECT OF TRANSITION BAND%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Characterize the filter performance
passband = F_fine < Fc;
F_passband = F_fine(passband);
H_passband = abs(H_fine(passband));

error_passband = abs(H_passband - 1);
[max_error, idx_max] = max(error_passband);
f_max_error = F_passband(idx_max);
H_max_error = H_passband(idx_max);
fprintf('Maximum passband error: %.4f\n', max_error);
fprintf('Frequency of maximum error: %.4f Hz\n', f_max_error);

figure;
plot(F_passband, H_passband, 'b', 'LineWidth', 1.5);
hold on;
yline(1, 'k--', 'Ideal Response');
plot(f_max_error, H_max_error, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 7);
plot([f_max_error f_max_error], ...
    [1 H_max_error], 'r--', 'LineWidth', 1.5);
text(f_max_error, H_max_error, ...
    sprintf(' Max error = %.4f\\n  f = %.1f Hz', ...
    max_error, f_max_error),'VerticalAlignment', 'bottom');
xlabel('Frequency (Hz)');
ylabel('Magnitude |H(f)|');
title('Zoomed Passband Magnitude Response');
ylim([0.85 1.2]);
grid on;


% Design a filter with a slower transition
Hmag2 = Hmag;
stopband_idx = find(Hmag2 == 0);
Hmag2(stopband_idx(1)) = 0.5;
Hmag2(stopband_idx(end)) = 0.5;

figure;
stem(F, Hmag2, "filled");
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Magnitude Response with 1-Sample Transition Band');
grid on;

H2 = Hmag2 .* Hphase;
h2 = ifft(H2, L);
h2 = real(h2);

figure;
stem(0:L-1, h2, "filled");
xlabel('Sample Index');
ylabel('Amplitude');
title('Impulse Response with 1-Sample Transition Band');
grid on;

%Compare designs
[H_fine2, ~] = freqz(h2, 1, 2048);
H_passband2 = abs(H_fine2(passband));
error_passband2 = abs(H_passband2 - 1);
[max_error2, idx_max2] = max(error_passband2);
f_max_error2 = F_passband(idx_max2);
H_max_error2 = H_passband2(idx_max2);
fprintf('New filter max passband error: %.4f at %.1f Hz\n', max_error2, f_max_error2);

figure;
plot(F_passband, H_passband2, 'b', 'LineWidth', 1.5);
hold on;
yline(1, 'k--', 'Ideal Response');
plot(f_max_error2, H_max_error2, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 7);
plot([f_max_error2 f_max_error2], [1 H_max_error2], 'r--', 'LineWidth', 1.5);
text(f_max_error2, H_max_error2, ...
    sprintf(' Max error = %.4f\n f = %.1f Hz', max_error2, f_max_error2), ...
    'VerticalAlignment', 'top', 'HorizontalAlignment', 'right');
xlabel('Frequency (Hz)');
ylabel('Magnitude |H(f)|');
title('Zoomed Passband Magnitude Response (1-Sample Transition Band)');
ylim([0.85 1.2]);
grid on;

F_stop1 = F(find(Hmag  == 0, 1));
F_stop2 = F(find(Hmag2 == 0, 1));
peak_stop1 = max(abs(H_fine(F_fine  >= F_stop1)));
peak_stop2 = max(abs(H_fine2(F_fine >= F_stop2)));
fprintf('Peak stopband magnitude: original = %.4f (%.1f dB), new = %.4f (%.1f dB)\n', ...
    peak_stop1, 20*log10(peak_stop1), peak_stop2, 20*log10(peak_stop2));

F_pass_last = max(F(Hmag == 1 & F < Fs/2));
fprintf('Transition width: original = %.1f Hz, new = %.1f Hz\n', ...
    F_stop1 - F_pass_last, F_stop2 - F_pass_last);

figure;
stem(0:L-1, h, 'filled');
hold on;
stem(0:L-1, h2, 'filled');
xlabel('Sample Index');
ylabel('Amplitude');
legend('h(n), no transition', 'h_2(n), 1-sample transition');
title('Impulse Response Comparison');
grid on;

fprintf('End sample h(0): original = %.4f, new = %.4f\n', h(1), h2(1));

%Optimize the transition sample value
T_vals = 0.1:0.01:0.9;
max_stop_err = zeros(size(T_vals));

for n = 1:length(T_vals)
    Hmag_T = Hmag;
    Hmag_T(stopband_idx(1))   = T_vals(n);
    Hmag_T(stopband_idx(end)) = T_vals(n);
    hT = real(ifft(Hmag_T .* Hphase, L));
    [HT, ~] = freqz(hT, 1, 2048);
    max_stop_err(n) = max(abs(HT(F_fine >= 975)));
end

results = table(T_vals', max_stop_err', ...
    'VariableNames', {'TransitionValue', 'MaxStopbandError'});
disp(results);

[min_err, i_opt] = min(max_stop_err);
T_opt = T_vals(i_opt);
fprintf('Optimal transition value: %.2f (max stopband error = %.4f)\n', T_opt, min_err);

figure;
plot(T_vals, max_stop_err, 'LineWidth', 1.5);
hold on;
plot(T_opt, min_err, 'ro', 'MarkerFaceColor', 'r');
xlabel('Transition band sample value');
ylabel('Max stopband error (F \geq 975 Hz)');
title('Max Stopband Error vs. Transition Sample Value');
grid on;