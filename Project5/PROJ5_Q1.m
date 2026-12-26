clear
clc

%Question 1: DTFT of a truncated sinusoid
M = 256;
n = 0 : M-1;
w0 = 0.25*pi;
A = 1;
x = A*cos(w0*n);

%Question 2: DFT of truncated sinusoid
N = 1024;
X = fft(x, N);
k = 0 : N-1;
stem(k, abs(X),'.');
xlabel('DFT Sample k');
ylabel('| X(k) |');

k1 = (N * w0) / (2 * pi)
k2 = N - k1
abs(X(k1+1))
abs(X(k2+1))

%Question 3: Fixing the amplitude
function plotSpectrumForAmplitudeEstimation(x,N)
    M = numel(x);
    X = fft(x, N);
    kpos = 1:floor(N/2+1);
    Xhat = abs(X(kpos))/M;
    k2 = 2:ceil(N/2);
    Xhat(k2) = 2*Xhat(k2);
    stem(kpos-1, Xhat, '.');
    xlabel('DFT Sample k');
    ylabel('| X(k) |');
    grid on;
end;

%Question 4: Test the estimation function
figure;
plotSpectrumForAmplitudeEstimation(x,N)

%Question 5: Test with other inputs
%Case 1: A = 5, M = 256, N = 1024, and ω = 0.25π
M = 256;
n = 0 : M-1;
w0 = 0.25*pi;
A = 5;
N = 1024;
x1 = A*cos(w0*n);
figure;
plotSpectrumForAmplitudeEstimation(x1, N);

%Case 2: A = 1, M = 256, N = 256, and ω = 0.25π
M = 256;
n = 0 : M-1;
w0 = 0.25*pi;
A = 1;
N = 256;
x2 = A*cos(w0*n);
figure;
plotSpectrumForAmplitudeEstimation(x2, N);

%Case 3: A = 1, M = 256, N = 1024, and ω = 0.2531π
M = 256;
n = 0 : M-1;
w0 = 0.2531*pi;
A = 1;
N = 1024;
x3 = A*cos(w0*n);
figure;
plotSpectrumForAmplitudeEstimation(x3, N);

%Question 6: Improve the DFT Spectral Analysis Function
function plotWindowedSpectrumForAmpEstimationVer1(x,win,N,Fs)
    x = x(:);
    win = win(:);

    M = numel(win);
    if numel(x) > M
        x = x(1:M);
    else
        M = numel(x);
        win = win(1:M);
    end
    
    X = fft(x .* win, N);
    kpos = 1:floor(N/2+1);
    f = (kpos-1)*Fs/N;
    Xhat = abs(X(kpos))/M;
    Xhat(2:end-1) = 2*Xhat(2:end-1);
    XdB = 20 * log10(Xhat);
    plot(f, XdB);
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    xlim([0 Fs/2]);
    grid on;
end;

function plotWindowedSpectrumForAmpEstimation(x,win,N,Fs)
    x = x(:);
    win = win(:);
    
    M = numel(win);
    if numel(x) > M
        x = x(1:M);
    else
        M = numel(x);
        win = win(1:M);
    end
    
    X = fft(x .* win, N);
    kpos = 1:floor(N/2+1);
    f = (kpos-1)*Fs/N;
    Xhat = abs(X(kpos))/sum(win);
    Xhat(2:end-1) = 2*Xhat(2:end-1);
    XdB = 20 * log10(Xhat);
    
    plot(f, XdB);
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    xlim([0 Fs/2]);
    grid on;
end;

%Test code
F0 = 300;
Fs = 1000;
N = 1024;
M = 256;
n = 0 : M-1;
x = cos(2*pi*F0*n/Fs);

win = ones(size(x));
figure;
plotWindowedSpectrumForAmpEstimationVer1(x,win,N,Fs);
ylim([-60 2]);
title('Rectangular window');

win = hamming(M, 'periodic');
figure;
plotWindowedSpectrumForAmpEstimationVer1(x,win,N,Fs);
ylim([-60 2]);
title('Hamming window (periodic)');

win = ones(size(x));
figure;
plotWindowedSpectrumForAmpEstimation(x,win,N,Fs);
ylim([-60 2]);
title('Rectangular window');

win = hamming(M, 'periodic');
figure;
plotWindowedSpectrumForAmpEstimation(x,win,N,Fs);
ylim([-60 2]);
title('Hamming window (periodic)');