% === Main Script to Batch Process Audio and Export WAV Files ===

clear; clc; close all;

% --- 1. Define Parameters (from your C code) ---
FS_target = 16000; % Target Sampling Frequency (16kHz)

% --- 2. SET GAIN VALUES (in dB) ---
% Set the EQ you want to export
gBass_dB = 6.0;
gMid_dB  = -6.0;
gTreble_dB = 3.0;

% --- 3. Get Filter Parameters (from C code) ---
fL = 100.0;  Q_L = 0.75; % Low-Shelf
fM = 1000.0; Q_M = 0.8;  % Mid-Peak
fH = 8000.0; Q_H = 0.75; % High-Shelf

% --- 4. Load and Prepare Built-in Audio ---
load handel.mat; % Loads 'y' (audio) and 'Fs' (sample rate)
disp('Loaded built-in audio: "handel.mat"');

% Resample audio to match our 16kHz project sample rate
if Fs ~= FS_target
    y = resample(y, FS_target, Fs);
    disp(['Resampled audio to ' num2str(FS_target) ' Hz']);
end
FS = FS_target;

% Ensure audio is mono
if size(y, 2) > 1
    y = mean(y, 2);
end

% Normalize audio to [-1, 1] range
audio_in_full = y / max(abs(y)) * 0.9;
audio_in_full = single(audio_in_full); % Use single precision

% --- 5. EXPORT THE ORIGINAL INPUT FILE ---
input_filename = 'input_original_16kHz.wav';
audiowrite(input_filename, audio_in_full, FS);
disp(['SUCCESS: Saved original audio to -> ' input_filename]);

% --- 6. Setup Filters (Coefficients & State) ---
[b, a] = rbj_low_shelf(FS, fL, gBass_dB, Q_L);
eqLow.b = b; eqLow.a = a; eqLow.z1 = 0; eqLow.z2 = 0;

[b, a] = rbj_peak(FS, fM, gMid_dB, Q_M);
eqMid.b = b; eqMid.a = a; eqMid.z1 = 0; eqMid.z2 = 0;

[b, a] = rbj_high_shelf(FS, fH, gTreble_dB, Q_H);
eqHigh.b = b; eqHigh.a = a; eqHigh.z1 = 0; eqHigh.z2 = 0;

% --- 7. Process Entire Audio File (Batch Mode) ---
disp('Processing audio...');
audio_out = zeros(size(audio_in_full), 'single');
for j = 1:length(audio_in_full)
    x = audio_in_full(j); % Current sample
    
    % Run the filter cascade
    [y_low, eqLow]   = biquad_run(eqLow, x);
    [y_mid, eqMid]   = biquad_run(eqMid, y_low);
    [y_high, eqHigh] = biquad_run(eqHigh, y_mid);
    
    audio_out(j) = y_high; % Store final sample
end
disp('Processing complete.');

% --- 8. EXPORT THE PROCESSED OUTPUT FILE ---
output_filename = 'output_equalized.wav';
% Normalize the output to prevent clipping on save
audio_out_normalized = audio_out / max(abs(audio_out)) * 0.9;
audiowrite(output_filename, audio_out_normalized, FS);
disp(['SUCCESS: Saved equalized audio to -> ' output_filename]);


% === LOCAL HELPER FUNCTIONS ===
% (These are all in the same file)

function [y, s_out] = biquad_run(s_in, x)
    % MATLAB version of your C code's 'biquad_run' (DF2T)
    y = s_in.b(1)*x + s_in.z1;
    s_out.z1 = s_in.b(2)*x + s_in.z2 - s_in.a(2)*y;
    s_out.z2 = s_in.b(3)*x - s_in.a(3)*y;
    
    s_out.b = s_in.b;
    s_out.a = s_in.a;
end

function [b, a] = rbj_low_shelf(FS, fc, gain_dB, Q)
    % Implements RBJ Low-Shelf filter
    A = 10^(gain_dB / 40);
    w0 = 2 * pi * fc / FS;
    cos_w0 = cos(w0);
    sin_w0 = sin(w0);
    alpha = sin_w0 / (2 * Q);
    
    b0 = A * ((A+1) - (A-1)*cos_w0 + 2*sqrt(A)*alpha);
    b1 = 2 * A * ((A-1) - (A+1)*cos_w0);
    b2 = A * ((A+1) - (A-1)*cos_w0 - 2*sqrt(A)*alpha);
    a0 = (A+1) + (A-1)*cos_w0 + 2*sqrt(A)*alpha;
    a1 = -2 * ((A-1) + (A+1)*cos_w0);
    a2 = (A+1) + (A-1)*cos_w0 - 2*sqrt(A)*alpha;
    
    b = [b0, b1, b2] / a0;
    a = [a0, a1, a2] / a0;
end

function [b, a] = rbj_peak(FS, fc, gain_dB, Q)
    % Implements RBJ Peaking filter
    A = 10^(gain_dB / 20);
    w0 = 2 * pi * fc / FS;
    cos_w0 = cos(w0);
    sin_w0 = sin(w0);
    alpha = sin_w0 / (2 * Q);
    
    b0 = 1 + alpha * A;
    b1 = -2 * cos_w0;
    b2 = 1 - alpha * A;
    a0 = 1 + alpha / A;
    a1 = -2 * cos_w0;
    a2 = 1 - alpha / A;
    
    b = [b0, b1, b2] / a0;
    a = [a0, a1, a2] / a0;
end

function [b, a] = rbj_high_shelf(FS, fc, gain_dB, Q)
    % Implements RBJ High-Shelf filter
    A = 10^(gain_dB / 40);
    w0 = 2 * pi * fc / FS;
    cos_w0 = cos(w0);
    sin_w0 = sin(w0);
    alpha = sin_w0 / (2 * Q);
    
    b0 = A * ((A+1) + (A-1)*cos_w0 + 2*sqrt(A)*alpha);
    b1 = -2 * A * ((A-1) + (A+1)*cos_w0);
    b2 = A * ((A+1) + (A-1)*cos_w0 - 2*sqrt(A)*alpha);
    a0 = (A+1) - (A-1)*cos_w0 + 2*sqrt(A)*alpha;
    a1 = 2 * ((A-1) - (A+1)*cos_w0);
    a2 = (A+1) - (A-1)*cos_w0 - 2*sqrt(A)*alpha;
    
    b = [b0, b1, b2] / a0;
    a = [a0, a1, a2] / a0;
end