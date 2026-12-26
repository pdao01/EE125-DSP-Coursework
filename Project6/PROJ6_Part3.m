clear
clc

Fs = 1000; 
Fpass = 100; 
Fstop = 175;
d1 = 0.02; 
d2 = 10^(-40/20);
L_pm = 26;                                 % equiripple length from Part II

% Cutoff of fir1 is the -6 dB point, so use the middle of the transition band
fc = (Fpass + Fstop)/2;                    % 137.5 Hz

% Hamming window, initial guess
L = L_pm;
h_ham = fir1(L-1, fc/(Fs/2), hamming(L));
[H, f] = freqz(h_ham, 1, 16384, Fs);  A = abs(H);
pb = f <= Fpass;  sb = f >= Fstop;
fprintf('Hamming L=%d fc=%.2f: passband err = %.4f, stopband = %.4f\n', L, fc, max(abs(A(pb)-1)), max(A(sb)));

figure; 
plot(f, A); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
title('Hamming, initial design');

figure; 
plot(f(pb), A(pb)); 
hold on; yline(1+d1,'r--'); 
yline(1-d1,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Hamming passband, initial');

figure; 
plot(f(sb), A(sb)); 
hold on; 
yline(d2,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Hamming stopband, initial');

% Hamming window, final design (length and cutoff adjusted)
L = 40; fc = 136;
h_ham = fir1(L-1, fc/(Fs/2), hamming(L));
[H, f] = freqz(h_ham, 1, 16384, Fs);  A = abs(H);
pb = f <= Fpass;  sb = f >= Fstop;
fprintf('Hamming L=%d fc=%.2f: passband err = %.4f, stopband = %.4f\n', L, fc, max(abs(A(pb)-1)), max(A(sb)));

figure; 
plot(f, A); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
title('Hamming, final design');

figure; 
plot(f(pb), A(pb)); 
hold on; 
yline(1+d1,'r--'); 
yline(1-d1,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Hamming passband, final');

figure; 
plot(f(sb), A(sb)); 
hold on; 
yline(d2,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Hamming stopband, final');
L_ham = L;

% Rectangular window, initial guess
L = L_pm; fc = (Fpass + Fstop)/2;
h_rect = fir1(L-1, fc/(Fs/2), rectwin(L));
[H, f] = freqz(h_rect, 1, 16384, Fs);  A = abs(H);
pb = f <= Fpass;  sb = f >= Fstop;
fprintf('Rect L=%d fc=%.2f: passband err = %.4f, stopband = %.4f\n', L, fc, max(abs(A(pb)-1)), max(A(sb)));

figure; 
plot(f, A); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
title('Rectangular, initial design');

figure; 
plot(f(pb), A(pb)); 
hold on; 
yline(1+d1,'r--'); 
yline(1-d1,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Rectangular passband, initial');

figure; 
plot(f(sb), A(sb)); 
hold on; 
yline(d2,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Rectangular stopband, initial');

% Rectangular window, final design (length and cutoff adjusted)
L = 204; fc = 120.75;
h_rect = fir1(L-1, fc/(Fs/2), rectwin(L));
[H, f] = freqz(h_rect, 1, 16384, Fs);  A = abs(H);
pb = f <= Fpass;  sb = f >= Fstop;
fprintf('Rect L=%d fc=%.2f: passband err = %.4f, stopband = %.4f\n', L, fc, max(abs(A(pb)-1)), max(A(sb)));

figure; 
plot(f, A); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
title('Rectangular, final design');

figure; 
plot(f(pb), A(pb)); 
hold on; 
yline(1+d1,'r--'); 
yline(1-d1,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Rectangular passband, final');

figure; 
plot(f(sb), A(sb)); 
hold on; 
yline(d2,'r--'); 
grid on; 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude');
title('Rectangular stopband, final');
L_rect = L;

% Run-time savings (cost per output sample is proportional to L)
fprintf('Savings vs Hamming:     %.1f %%\n', 100*(L_ham  - L_pm)/L_ham);
fprintf('Savings vs rectangular: %.1f %%\n', 100*(L_rect - L_pm)/L_rect);