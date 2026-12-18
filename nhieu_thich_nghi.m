% =========================================================================
% DANH GIA 3 THUAT TOAN LOC THICH NGHI (LMS, NLMS, RLS) TREN 4 LOAI NHIEU
% Bao gom: Tin hieu goc, Ket qua loc tung thuat toan, Phan tich PSD & SNR/MSE
% =========================================================================
clc;
clear all;
close all;

% -------------------------------------------------------------------------
% 1. NAP DU LIEU VA TAO 4 LOAI NHIEU (Theo dung cau truc finalplotting.m)
% -------------------------------------------------------------------------
load('ECG_database.mat');
fs = 1000;                                  % Tan so lay mau 1000 Hz

% Tin hieu ECG goc sach chuan hoa ve don vi mV
d1 = Org_Data1(2,:) / 200;                  % Dung cho WGN, BWN, MAN
d2 = Org_Data2(2,:) / 200;                  % Dung cho EMN

% 4 loai nhieu dau vao
noise_wn  = wn / 10;                        % 1. Nhieu trang Gauss (WGN)
noise_bwn = Org_bw_noise(1,1:5000) / 200;   % 2. Nhieu troi duong nen (BWN)
noise_emn = Org_em_noise(1,1:5000) / 200;   % 3. Nhieu chuyen dong dien cuc (EMN)
noise_man = Org_ma_noise(1,1:5000) / 200;   % 4. Nhieu co bap (MAN)

% Cong nhieu vao tin hieu ECG sach
x_wn  = d1 + noise_wn;
x_bwn = d1 + noise_bwn;
x_emn = d2 + noise_emn;
x_man = d1 + noise_man;

% -------------------------------------------------------------------------
% 2. KHOI TAO THAM SO BO LOC THICH NGHI
% -------------------------------------------------------------------------
lamda = 1;      % He so quen cho RLS
mu    = 0.02;   % Buoc nhay cho LMS
a     = 0.1;    % Hang so tranh chia cho 0 trong NLMS
mu2   = 0.02;   % Buoc nhay cho NLMS
M1    = 2;      % Bac bo loc LMS
M2    = 2;      % Bac bo loc NLMS
M3    = 2;      % Bac bo loc RLS

% -------------------------------------------------------------------------
% 3. CHAY BO LOC QUA 4 LOAI NHIEU
% -------------------------------------------------------------------------
% --- Nhieu trang Gauss (WGN) ---
[e_lms_wn,  ~, ~] = myLMS(x_wn,  noise_wn,  mu,    M1);
[e_nlms_wn, ~, ~] = myNLMS(x_wn, noise_wn,  mu2,   M2, a);
[e_rls_wn,  ~, ~] = myRLS(x_wn,  noise_wn,  lamda, M3);

% --- Nhieu troi duong nen (BWN) ---
[e_lms_bwn,  ~, ~] = myLMS(x_bwn,  noise_bwn, mu,    M1);
[e_nlms_bwn, ~, ~] = myNLMS(x_bwn, noise_bwn, mu2,   M2, a);
[e_rls_bwn,  ~, ~] = myRLS(x_bwn,  noise_bwn, lamda, M3);

% --- Nhieu chuyen dong dien cuc (EMN) ---
[e_lms_emn,  ~, ~] = myLMS(x_emn,  noise_emn, mu,    M1);
[e_nlms_emn, ~, ~] = myNLMS(x_emn, noise_emn, mu2,   M2, a);
[e_rls_emn,  ~, ~] = myRLS(x_emn,  noise_emn, lamda, M3);

% --- Nhieu co bap (MAN) ---
[e_lms_man,  ~, ~] = myLMS(x_man,  noise_man, mu,    M1);
[e_nlms_man, ~, ~] = myNLMS(x_man, noise_man, mu2,   M2, a);
[e_rls_man,  ~, ~] = myRLS(x_man,  noise_man, lamda, M3);

% -------------------------------------------------------------------------
% 4. HIEN THI TIN HIEU GOC VA ANH DANH GIA TUNG THUAT TOAN
% -------------------------------------------------------------------------
% === ANH 1: TIN HIEU ECG GOC SACH ===
figure(1);
set(gcf, 'Name', 'Tin hieu ECG goc sach', 'NumberTitle', 'off');
subplot(2,1,1);
plot(d1, 'Color', [0 0.45 0.74], 'LineWidth', 1); grid on;
title('Tin hieu ECG goc sach 1 (d1 - Dung cho WGN, BWN, MAN)');
xlabel('Mau (Samples)'); ylabel('Bien do (mV)');

subplot(2,1,2);
plot(d2, 'Color', [0.49 0.18 0.56], 'LineWidth', 1); grid on;
title('Tin hieu ECG goc sach 2 (d2 - Dung cho EMN)');
xlabel('Mau (Samples)'); ylabel('Bien do (mV)');

% === ANH 2: DANH GIA THUAT TOAN LMS QUA 4 LOAI NHIEU ===
figure(2);
set(gcf, 'Name', 'Danh gia thuat toan LMS', 'NumberTitle', 'off');
subplot(4,1,1); plot(x_wn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_lms_wn, 'r'); grid on;
title('LMS - Khu nhieu trang Gauss (WGN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc LMS');

subplot(4,1,2); plot(x_bwn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_lms_bwn, 'r'); grid on;
title('LMS - Khu nhieu troi duong nen (BWN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc LMS');

subplot(4,1,3); plot(x_emn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_lms_emn, 'r'); grid on;
title('LMS - Khu nhieu chuyen dong dien cuc (EMN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc LMS');

subplot(4,1,4); plot(x_man, 'Color', [0.75 0.75 0.75]); hold on; plot(e_lms_man, 'r'); grid on;
title('LMS - Khu nhieu co bap (MAN)'); xlabel('Mau (Samples)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc LMS');

% === ANH 3: DANH GIA THUAT TOAN NLMS QUA 4 LOAI NHIEU ===
figure(3);
set(gcf, 'Name', 'Danh gia thuat toan NLMS', 'NumberTitle', 'off');
subplot(4,1,1); plot(x_wn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_nlms_wn, 'b'); grid on;
title('NLMS - Khu nhieu trang Gauss (WGN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc NLMS');

subplot(4,1,2); plot(x_bwn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_nlms_bwn, 'b'); grid on;
title('NLMS - Khu nhieu troi duong nen (BWN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc NLMS');

subplot(4,1,3); plot(x_emn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_nlms_emn, 'b'); grid on;
title('NLMS - Khu nhieu chuyen dong dien cuc (EMN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc NLMS');

subplot(4,1,4); plot(x_man, 'Color', [0.75 0.75 0.75]); hold on; plot(e_nlms_man, 'b'); grid on;
title('NLMS - Khu nhieu co bap (MAN)'); xlabel('Mau (Samples)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc NLMS');

% === ANH 4: DANH GIA THUAT TOAN RLS QUA 4 LOAI NHIEU ===
figure(4);
set(gcf, 'Name', 'Danh gia thuat toan RLS', 'NumberTitle', 'off');
subplot(4,1,1); plot(x_wn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_rls_wn, 'Color', [0 0.6 0]); grid on;
title('RLS - Khu nhieu trang Gauss (WGN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc RLS');

subplot(4,1,2); plot(x_bwn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_rls_bwn, 'Color', [0 0.6 0]); grid on;
title('RLS - Khu nhieu troi duong nen (BWN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc RLS');

subplot(4,1,3); plot(x_emn, 'Color', [0.75 0.75 0.75]); hold on; plot(e_rls_emn, 'Color', [0 0.6 0]); grid on;
title('RLS - Khu nhieu chuyen dong dien cuc (EMN)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc RLS');

subplot(4,1,4); plot(x_man, 'Color', [0.75 0.75 0.75]); hold on; plot(e_rls_man, 'Color', [0 0.6 0]); grid on;
title('RLS - Khu nhieu co bap (MAN)'); xlabel('Mau (Samples)'); ylabel('Bien do (mV)'); legend('Nhieu', 'Sau loc RLS');

% -------------------------------------------------------------------------
% 5. PHAN TICH MAT DO PHO CONG SUAT (PSD) TRUOC VA SAU KHI LOC
% -------------------------------------------------------------------------
% Ham tinh PSD (don vi dB/Hz) khong phu thuoc phien ban MATLAB
nfft = 2^nextpow2(length(d1));
f_axis = (0:nfft/2) * (fs / nfft);
calc_psd = @(sig) 10 * log10((abs(fft(sig(:), nfft)).^2 / (length(sig) * fs)) + 1e-12);

% Bang mau tuong phan cao de de quan sat cac duong pho chong len nhau
c_noisy = [0.65 0.65 0.65];     % Mau xam dam cho tin hieu chua loc
c_lms   = [0.85 0.15 0.15];     % Mau do cam cho LMS
c_nlms  = [0.00 0.45 0.85];     % Mau xanh duong sang cho NLMS
c_rls   = [0.00 0.65 0.25];     % Mau xanh la dam cho RLS

figure(5);
set(gcf, 'Name', 'Phan tich mat do pho cong suat (PSD)', 'NumberTitle', 'off');

% --- PSD 1: Nhieu trang Gauss (WGN) ---
P_in = calc_psd(x_wn); P_l = calc_psd(e_lms_wn); P_n = calc_psd(e_nlms_wn); P_r = calc_psd(e_rls_wn);
subplot(2,2,1);
plot(f_axis, P_in(1:nfft/2+1), 'Color', c_noisy, 'LineWidth', 1.3); hold on;
plot(f_axis, P_l(1:nfft/2+1),  'Color', c_lms,   'LineWidth', 1.1);
plot(f_axis, P_n(1:nfft/2+1),  '--', 'Color', c_nlms, 'LineWidth', 1.1);
plot(f_axis, P_r(1:nfft/2+1),  'Color', c_rls,   'LineWidth', 1.2);
grid on; xlim([0 150]);
title('Phan tich PSD - Nhieu trang Gauss (WGN)');
xlabel('Tan so (Hz)'); ylabel('Mat do pho (dB/Hz)');
legend('Truoc loc', 'LMS', 'NLMS', 'RLS');

% --- PSD 2: Nhieu troi duong nen (BWN) ---
P_in = calc_psd(x_bwn); P_l = calc_psd(e_lms_bwn); P_n = calc_psd(e_nlms_bwn); P_r = calc_psd(e_rls_bwn);
subplot(2,2,2);
plot(f_axis, P_in(1:nfft/2+1), 'Color', c_noisy, 'LineWidth', 1.3); hold on;
plot(f_axis, P_l(1:nfft/2+1),  'Color', c_lms,   'LineWidth', 1.1);
plot(f_axis, P_n(1:nfft/2+1),  '--', 'Color', c_nlms, 'LineWidth', 1.1);
plot(f_axis, P_r(1:nfft/2+1),  'Color', c_rls,   'LineWidth', 1.2);
grid on; xlim([0 60]); % Zoom sau vao vung tan so thap 0-60Hz cua BWN
title('Phan tich PSD - Troi duong nen (BWN)');
xlabel('Tan so (Hz)'); ylabel('Mat do pho (dB/Hz)');
legend('Truoc loc', 'LMS', 'NLMS', 'RLS');

% --- PSD 3: Nhieu chuyen dong dien cuc (EMN) ---
P_in = calc_psd(x_emn); P_l = calc_psd(e_lms_emn); P_n = calc_psd(e_nlms_emn); P_r = calc_psd(e_rls_emn);
subplot(2,2,3);
plot(f_axis, P_in(1:nfft/2+1), 'Color', c_noisy, 'LineWidth', 1.3); hold on;
plot(f_axis, P_l(1:nfft/2+1),  'Color', c_lms,   'LineWidth', 1.1);
plot(f_axis, P_n(1:nfft/2+1),  '--', 'Color', c_nlms, 'LineWidth', 1.1);
plot(f_axis, P_r(1:nfft/2+1),  'Color', c_rls,   'LineWidth', 1.2);
grid on; xlim([0 100]);
title('Phan tich PSD - Chuyen dong dien cuc (EMN)');
xlabel('Tan so (Hz)'); ylabel('Mat do pho (dB/Hz)');
legend('Truoc loc', 'LMS', 'NLMS', 'RLS');

% --- PSD 4: Nhieu co bap (MAN) ---
P_in = calc_psd(x_man); P_l = calc_psd(e_lms_man); P_n = calc_psd(e_nlms_man); P_r = calc_psd(e_rls_man);
subplot(2,2,4);
plot(f_axis, P_in(1:nfft/2+1), 'Color', c_noisy, 'LineWidth', 1.3); hold on;
plot(f_axis, P_l(1:nfft/2+1),  'Color', c_lms,   'LineWidth', 1.1);
plot(f_axis, P_n(1:nfft/2+1),  '--', 'Color', c_nlms, 'LineWidth', 1.1);
plot(f_axis, P_r(1:nfft/2+1),  'Color', c_rls,   'LineWidth', 1.2);
grid on; xlim([0 150]);
title('Phan tich PSD - Nhieu co bap (MAN)');
xlabel('Tan so (Hz)'); ylabel('Mat do pho (dB/Hz)');
legend('Truoc loc', 'LMS', 'NLMS', 'RLS');

% -------------------------------------------------------------------------
% 6. TINH TOAN VA HIEN THI BANG DANH GIA SNR, MSE TREN COMMAND WINDOW
% -------------------------------------------------------------------------
calc_mse = @(clean, est) mean((clean(:) - est(:)).^2);
calc_snr = @(clean, est) 10 * log10(sum(clean(:).^2) / sum((clean(:) - est(:)).^2));

% Tinh SNR dau vao truoc khi loc
snr_in_wn  = calc_snr(d1, x_wn);
snr_in_bwn = calc_snr(d1, x_bwn);
snr_in_emn = calc_snr(d2, x_emn);
snr_in_man = calc_snr(d1, x_man);

fprintf('\n========================= BANG DANH GIA HIEU NANG BO LOC =========================\n');
fprintf('Nhieu | Thuat toan |   MSE (mV^2)   | SNR vao (dB) | SNR ra (dB) | Cai thien (dB)\n');
fprintf('----------------------------------------------------------------------------------\n');

% WGN
fprintf('WGN   | LMS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_lms_wn),  snr_in_wn,  calc_snr(d1, e_lms_wn),  calc_snr(d1, e_lms_wn)  - snr_in_wn);
fprintf('WGN   | NLMS       |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_nlms_wn), snr_in_wn,  calc_snr(d1, e_nlms_wn), calc_snr(d1, e_nlms_wn) - snr_in_wn);
fprintf('WGN   | RLS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_rls_wn),  snr_in_wn,  calc_snr(d1, e_rls_wn),  calc_snr(d1, e_rls_wn)  - snr_in_wn);
fprintf('----------------------------------------------------------------------------------\n');

% BWN
fprintf('BWN   | LMS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_lms_bwn),  snr_in_bwn, calc_snr(d1, e_lms_bwn),  calc_snr(d1, e_lms_bwn)  - snr_in_bwn);
fprintf('BWN   | NLMS       |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_nlms_bwn), snr_in_bwn, calc_snr(d1, e_nlms_bwn), calc_snr(d1, e_nlms_bwn) - snr_in_bwn);
fprintf('BWN   | RLS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_rls_bwn),  snr_in_bwn, calc_snr(d1, e_rls_bwn),  calc_snr(d1, e_rls_bwn)  - snr_in_bwn);
fprintf('----------------------------------------------------------------------------------\n');

% EMN
fprintf('EMN   | LMS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d2, e_lms_emn),  snr_in_emn, calc_snr(d2, e_lms_emn),  calc_snr(d2, e_lms_emn)  - snr_in_emn);
fprintf('EMN   | NLMS       |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d2, e_nlms_emn), snr_in_emn, calc_snr(d2, e_nlms_emn), calc_snr(d2, e_nlms_emn) - snr_in_emn);
fprintf('EMN   | RLS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d2, e_rls_emn),  snr_in_emn, calc_snr(d2, e_rls_emn),  calc_snr(d2, e_rls_emn)  - snr_in_emn);
fprintf('----------------------------------------------------------------------------------\n');

% MAN
fprintf('MAN   | LMS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_lms_man),  snr_in_man, calc_snr(d1, e_lms_man),  calc_snr(d1, e_lms_man)  - snr_in_man);
fprintf('MAN   | NLMS       |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_nlms_man), snr_in_man, calc_snr(d1, e_nlms_man), calc_snr(d1, e_nlms_man) - snr_in_man);
fprintf('MAN   | RLS        |    %.6f    |    %6.2f    |   %6.2f    |    +%6.2f\n', calc_mse(d1, e_rls_man),  snr_in_man, calc_snr(d1, e_rls_man),  calc_snr(d1, e_rls_man)  - snr_in_man);
fprintf('==================================================================================\n');