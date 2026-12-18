% =========================================================================
% XU LY TIN HIEU ECG BANG THUAT TOAN PAN-TOMPKINS
% Lay dau vao tu finalplotting.m (Nhieu luoi dien 50Hz)
% =========================================================================
clc;
clear all;
close all;

% -------------------------------------------------------------------------
% 1. TAO TIN HIEU DAU VAO (Giong finalplotting.m, chinh PLI thanh 50Hz)
% -------------------------------------------------------------------------
load('ECG_database.mat');
fs = 1000;                                      % Tan so lay mau 1000 Hz
d1 = Org_Data1(2,:) / 200;                      % Tin hieu ECG goc sach (mV)

% Tao nhieu luoi dien 50Hz (thay cho 60Hz o file goc)
noise_pli_50 = 0.1 * sin(2 * pi * 50 * (0:length(d1)-1) / fs);

% Tin hieu dau vao bi nhiem nhieu 50Hz
x_input = d1 + noise_pli_50;
N = length(x_input);
t = (0:N-1) / fs;

% -------------------------------------------------------------------------
% 2. CAC GIAI DOAN CUA THUAT TOAN PAN-TOMPKINS
% -------------------------------------------------------------------------
% Giai doan 1: Loc thong dai (Bandpass Filter: 5 - 15 Hz)
% Ket hop loc thong thap va loc thong cao de loai bo nhieu 50Hz va troi duong co so
f1 = 5;                                         % Tan so cat duoi (Hz)
f2 = 15;                                        % Tan so cat tren (Hz)
Wn = [f1 f2] * 2 / fs;                          % Chuan hoa tan so Nyquist
[b, a] = butter(3, Wn, 'bandpass');             % Bo loc Butterworth bac 3
ecg_bp = filtfilt(b, a, x_input);               % Loc 2 chieu khong tre pha
ecg_bp = ecg_bp / max(abs(ecg_bp));             % Chuan hoa bien do

% Giai doan 2: Dao ham (Derivative)
% Nhan manh do doc lon cua phuc bo QRS
% Bo loc dao ham 5 diem chuan cua Pan-Tompkins: H(z) = (1/8T)(-z^-2 - 2z^-1 + 2z^1 + z^2)
h_der = [-1 -2 0 2 1] * (fs / 8);
ecg_der = conv(ecg_bp, h_der, 'same');
ecg_der = ecg_der / max(abs(ecg_der));          % Chuan hoa bien do

% Giai doan 3: Binh phuong (Squaring)
% Dua toan bo tin hieu ve duong va khuech dai phi tuyen cac dinh doc QRS
ecg_sqr = ecg_der .^ 2;
ecg_sqr = ecg_sqr / max(abs(ecg_sqr));          % Chuan hoa bien do

% Giai doan 4: Tich phan cua so truot (Moving Window Integration - MWI)
% Lam tron va lay thong tin do rong phuc bo QRS (cua so chuan ~150ms)
win_width = round(0.150 * fs);                  % Do rong cua so = 150 mau (voi fs=1000Hz)
h_mwi = ones(1, win_width) / win_width;
ecg_mwi = conv(ecg_sqr, h_mwi, 'same');
ecg_mwi = ecg_mwi / max(abs(ecg_mwi));          % Chuan hoa bien do

% -------------------------------------------------------------------------
% 3. PHAT HIEN DINH R (THRESHOLDING & PEAK DETECTION)
% -------------------------------------------------------------------------
% Tim dinh tren tin hieu tich phan MWI voi khoang cach toi thieu 200ms (300 nhip/phut)
min_dist = round(0.2 * fs);
[pks_mwi, locs_mwi] = findpeaks(ecg_mwi, 'MinPeakDistance', min_dist);

% Thiet lap nguong thich nghi co ban (Adaptive Thresholding)
SPKI = max(ecg_mwi(1:round(2*fs))) * 0.25;      % Muc dinh tin hieu khoi tao
NPKI = mean(ecg_mwi(1:round(2*fs))) * 0.5;      % Muc nhieu khoi tao
THRESHOLD_I1 = NPKI + 0.25 * (SPKI - NPKI);     % Nguong phat hien dinh

qrs_peaks_loc = [];
search_win = round(0.05 * fs);                  % Cua so tim dinh thuc te (+/- 50ms)

for i = 1:length(locs_mwi)
    if pks_mwi(i) >= THRESHOLD_I1
        % Cap nhat muc dinh tin hieu
        SPKI = 0.125 * pks_mwi(i) + 0.875 * SPKI;
        
        % Anh xa nguoc lai tin hieu sau loc thong dai de tim vi tri dinh R chinh xac
        idx_start = max(1, locs_mwi(i) - search_win);
        idx_end = min(N, locs_mwi(i) + search_win);
        [~, max_idx] = max(ecg_bp(idx_start:idx_end));
        r_loc = idx_start + max_idx - 1;
        
        qrs_peaks_loc = [qrs_peaks_loc, r_loc];
    else
        % Cap nhat muc nhieu
        NPKI = 0.125 * pks_mwi(i) + 0.875 * NPKI;
    end
    % Cap nhat lai nguong
    THRESHOLD_I1 = NPKI + 0.25 * (SPKI - NPKI);
end
qrs_peaks_loc = unique(qrs_peaks_loc);          % Loai bo vi tri trung lap (neu co)

% =========================================================================
% 4. HIEN THI 6 ANH KET QUA (TIENG VIET KHONG DAU)
% =========================================================================

% --- ANH 1: BIEU DO TONG QUAT QUA TRINH PAN-TOMPKINS ---
figure(1);
set(gcf, 'Name', 'Tong quat Pan-Tompkins', 'NumberTitle', 'off');

subplot(5,1,1);
plot(x_input, 'k'); grid on;
title('1. Tin hieu ECG dau vao nhiem nhieu luoi dien 50Hz');
ylabel('Bien do (mV)');

subplot(5,1,2);
plot(ecg_bp, 'b'); grid on;
title('2. Qua bo loc thong dai (5 - 15 Hz)');
ylabel('Bien do');

subplot(5,1,3);
plot(ecg_der, 'm'); grid on;
title('3. Qua bo loc dao ham (Derivative)');
ylabel('Bien do');

subplot(5,1,4);
plot(ecg_sqr, 'r'); grid on;
title('4. Qua khoi binh phuong (Squaring)');
ylabel('Bien do');

subplot(5,1,5);
plot(ecg_mwi, 'g', 'LineWidth', 1.2); hold on;
plot(qrs_peaks_loc, ecg_mwi(qrs_peaks_loc), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 5);
grid on;
title('5. Tich phan cua so truot (MWI) va Dinh R phat hien duoc');
xlabel('Mau (Samples)'); ylabel('Bien do');

% --- ANH 2: TIN HIEU GOC VA TIN HIEU BI NHIEU 50HZ ---
figure(2);
set(gcf, 'Name', 'Tin hieu goc va Tin hieu nhieu', 'NumberTitle', 'off');
subplot(2,1,1);
plot(d1, 'b'); grid on;
title('Tin hieu ECG goc sach (d1)');
xlabel('Mau (Samples)'); ylabel('Bien do (mV)');

subplot(2,1,2);
plot(x_input, 'k'); grid on;
title('Tin hieu ECG dau vao bi nhiem nhieu luoi dien 50Hz');
xlabel('Mau (Samples)'); ylabel('Bien do (mV)');

% --- ANH 3: GIAI DOAN 1 - LOC THONG DAI ---
figure(3);
set(gcf, 'Name', 'Giai doan 1: Loc thong dai', 'NumberTitle', 'off');
plot(ecg_bp, 'b'); grid on;
title('Giai doan 1: Tin hieu sau loc thong dai (Bandpass Filter 5 - 15 Hz)');
xlabel('Mau (Samples)'); ylabel('Bien do chuan hoa');

% --- ANH 4: GIAI DOAN 2 - DAO HAM ---
figure(4);
set(gcf, 'Name', 'Giai doan 2: Dao ham', 'NumberTitle', 'off');
plot(ecg_der, 'm'); grid on;
title('Giai doan 2: Tin hieu sau phep tinh dao ham (Derivative)');
xlabel('Mau (Samples)'); ylabel('Bien do chuan hoa');

% --- ANH 5: GIAI DOAN 3 - BINH PHUONG ---
figure(5);
set(gcf, 'Name', 'Giai doan 3: Binh phuong', 'NumberTitle', 'off');
plot(ecg_sqr, 'r'); grid on;
title('Giai doan 3: Tin hieu sau phep binh phuong (Squaring)');
xlabel('Mau (Samples)'); ylabel('Bien do chuan hoa');

% --- ANH 6: GIAI DOAN 4 - TICH PHAN CUA SO TRUOT & KET QUA DINH R ---
figure(6);
set(gcf, 'Name', 'Giai doan 4: MWI va Dinh R', 'NumberTitle', 'off');
subplot(2,1,1);
plot(ecg_mwi, 'g', 'LineWidth', 1.2); grid on;
title('Giai doan 4: Tin hieu qua tich phan cua so truot (Moving Window Integration)');
xlabel('Mau (Samples)'); ylabel('Bien do chuan hoa');

subplot(2,1,2);
plot(x_input, 'k'); hold on;
plot(qrs_peaks_loc, x_input(qrs_peaks_loc), 'rv', 'MarkerFaceColor', 'r', 'MarkerSize', 7);
grid on;
title(['Ket qua phat hien dinh R tren tin hieu ECG (Tong so dinh: ', num2str(length(qrs_peaks_loc)), ')']);
xlabel('Mau (Samples)'); ylabel('Bien do (mV)');
legend('Tin hieu ECG 50Hz', 'Dinh R phat hien');