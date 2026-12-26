clear
clc

Fs = 1000;
Fc = 100;

% Determine the filter length %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
Fs = 1000;
Fpass = 100;
Fstop = 175;
d1 = 0.02;                 
d2 = 10^(-40/20);          

[n, fo, ao, w] = firpmord([Fpass Fstop], [1 0], [d1 d2], Fs);
L_firpm = n + 1;   
% fprintf('firpmord length: %d\n', L_firpm);

% Design the Equirriple Filter %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Fix the order/length and design the filter using the Parks-McClellan algorithm
adj = 2;                         
N = n + adj;               
L = N + 1;
hpm = firpm(N, fo, ao, w);

[Hpm, f] = freqz(hpm, 1, 16384, Fs);   % dense grid so the band edges are checked
A = abs(Hpm);

pb = f <= Fpass;
sb = f >= Fstop;
pb_err = max(abs(A(pb) - 1));
sb_err = max(A(sb));
% fprintf('L = %d: max passband error = %.4f (spec %.2f), max stopband = %.4f = %.1f dB (spec %.2f = -40 dB)\n', ...
%          L, pb_err, d1, sb_err, 20*log10(sb_err), d2);

% Plot the magnitude response and verify design by making zoomed in plots
figure;
plot(f, A, 'LineWidth', 1.3);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title(sprintf('Equiripple Lowpass Filter Magnitude Response, L = %d', L));
grid on;

% Zoomed passband
figure;
plot(f(pb), A(pb), 'LineWidth', 1.3); hold on;
yline(1 + d1, 'r--'); yline(1 - d1, 'r--');
xlabel('Frequency (Hz)'); ylabel('Magnitude (linear)');
title(sprintf('Passband, L = %d (red = 1 \\pm \\delta_1)', L));
grid on;

% Zoomed stopband
figure;
plot(f(sb), A(sb), 'LineWidth', 1.3); hold on;
yline(d2, 'r--');
xlabel('Frequency (Hz)'); ylabel('Magnitude (linear)');
title(sprintf('Stopband, L = %d (red = \\delta_2)', L));
grid on;