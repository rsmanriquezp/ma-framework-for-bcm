
% Alpha waveform function
% Used for individual twitch contraction

function [twitch]=alpha_twitch(tau,fs,tmax)

t=0:1/fs:tmax-1/fs;
twitch = (t)/(tau^2) .* exp(-(t - tau)/tau);
