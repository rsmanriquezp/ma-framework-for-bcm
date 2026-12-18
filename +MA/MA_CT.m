function pT = MA_CT(fs,fmax,tmax)
% Cricothyroid or CT
%
% 440 MU, with ~20 fibers each (Neto et al 2008).
% 44 MU per group of MU (GMU)
%
% 47% of fibers are slow
% 53% of fibers are fast (Happak et al 1989 - Teig et al 1978)
%
% 4 Slow GMUs, 5 Fast GMUs and 1 mixed 

% Total GMUs
Nmax = 10;
% MU per GMU
Nmu = 44;
% Fibers per GMU
n=20;

% Alpha twitches - Martensson & Skoglund 1964 (simplified)
slowTwitch = MA.alpha_twitch(0.035,fs,0.5); %Slow twitch - 35[ms]
fastTwitch = MA.alpha_twitch(0.015,fs,0.5); %Fast twitch - 15[ms]

Na=min(Nmax, round(fmax/5)); % Rule of five 

pT=zeros(1,tmax*fs);

% CV ISI function - Moritz 2005
CVisi=@(F)(10+20*exp(-F/50))/100;

for j=1:Na
    
     clear deltas pGMU
    
     % Rule of five %%%%%%%%%%%
     Fj=fmax-5*(j-1)+2*randn;
     f=min(Fj,150); % Maximum frequency of fire is 150[Hz] (Martensson & Skoglund 1964)
     if f <= 0
         continue; % A nonpositive firing rate generates no spikes
     end
     T=1/f;
     Nspikes=round(1.1*tmax/T);
     
     % Jitter %%%%%%%%%%%%%%%%%
     %sig=0.2*T; % CV of 0.2
     sig=CVisi(f)*T;
     jitter=sig*randn(Nmu,Nspikes);
     
     % Spike intervals %%%%%%%%%%%%%%%%%%%%%%
     deltas=zeros(Nmu,round(tmax*fs));
     intervals=T*ones(Nmu,Nspikes)+jitter;
     impulseTimes=cumsum(intervals,2);
     
     % Convolution %%%%%%%%%%%%%%%%%%%%%%%%%
     pGMU = zeros(1,tmax*fs);
     for k=1:Nmu % MU iteration
        % Spike vector %%%%%%%%%%%%%%%%%%%%%%%%
        spikes=round((impulseTimes(k,:))*fs);
        spikes(spikes<=0)=1;
        deltas(k,spikes)=1;
        if j < 5
            ps=conv(slowTwitch,deltas(k,:));
        elseif j == 5
            ps=+0.7*conv(slowTwitch,deltas(k,:))+0.3*conv(fastTwitch,deltas(k,:));

        else
            ps=conv(fastTwitch,deltas(k,:));
        end
        % Summation over a GMU
        pGMU = n*ps(1:tmax*fs) + pGMU;
        
     end
     
     % Total Summation
     pT=pGMU + pT;
end

% Normalization factor
% Obtained for maximum value when all GMUs are saturated
normalizationFactor = 3.6072e+06; 
pT=pT/normalizationFactor;

