
% Herbst and Schorfheide small-scale New Keynesian model replication
  
  
% Endogenous Variables
var
envy           ${\hat{y}}$                   (long_name='Output')
envpi          ${\hat{\pi}}$                 (long_name='Inflation')
envR           ${\hat{R}}$                   (long_name='Nominal interest rate')
exvg           ${\hat{g}}$                   (long_name='Exogenous spending shock process')
exvz           ${\hat{z}}$                   (long_name='Technology shock process')
exvmp	       ${\hat{mp}}$                  (long_name='Monetary policy shock process')	

% Measurement Equation Variables
obsgry              ${YGR}$                      (long_name='Output growth')  
obspi               ${INFL}$                     (long_name='Inflation')
obsR                ${INT}$                      (long_name='Federal funds rate')       
;

% Exogenous Variables
varexo
shg       ${\epsilon_g}$       (long_name='Exogenous spending shock')
shz       ${\epsilon_z}$       (long_name='Technology shock')
shR       ${\epsilon_R}$       (long_name='Monetary policy shock')
;

% Parameters
parameters
parrhomp        ${\rho_mp}$     	     (long_name='First-order autocorrelation of monetary policy shock process')
partau          ${\tau}$                 (long_name='Power utility parameter')
parkappa        ${\kappa}$               (long_name='Slope of New Keynesian Phillips curve')
parrhoR         ${\rho_R}$               (long_name='Monetary policy rule persistence parameter')
parpsi1         ${\psi_1}$               (long_name='Monetary policy rule sensitivity to current inflation')
parpsi2         ${\psi_2}$               (long_name='Monetary policy rule sensitivity to current output gap')
parrhog         ${\rho_g}$               (long_name='First-order autocorrelation of exogenous spending shock process')
parrhoz         ${\rho_z}$               (long_name='First-order autocorrelation of technology shock process')
parrA           ${r^{(A)}}$              (long_name='Steady state real interest rate')
parpiA          ${\pi^{(A)}}$            (long_name='Steady state inflation rate')
pargammaQ       ${\gamma^{(Q)}}$         (long_name='Steady state growth rate of the economy')
;

% Estimated Parameters Initialization

shocks;
var shg;
stderr 0.0125;
var shz;
stderr 0.0063;
var shR;
stderr 0.0050;
end;

parrhomp = 0;
partau = 2;
parkappa = 0.5;
parrhoR = 0.5;
parpsi1 = 1.5;
parpsi2 = 0.5;
parrhog = 0.5;
parrhoz = 0.5;
parrA = 0.5;
parpiA = 7;
pargammaQ = 0.4;

model(linear);
% Composite Parameters (deal with parameter dependencies)
#parbeta = 1/(1+(parrA/400));

% Model Equations
[name='1. Dynamic IS curve']
%envy = envy(+1) - (1/partau)*envR + (1/partau)*envpi(+1) + (1/partau)*parrhoz*exvz + (1-parrhog)*exvg;
envy + (1/partau)*envR = envy(+1) + (1/partau)*envpi(+1) + (1/partau)*parrhoz*exvz + (1-parrhog)*exvg;

[name='2. New Keynesian Phillips curve']
%envpi = parbeta*envpi(+1) + parkappa*envy - parkappa*exvg;
envpi - parkappa*envy = parbeta*envpi(+1) - parkappa*exvg;

[name='3. Monetary policy rule']
%envR = parrhoR*envR(-1) + (1-parrhoR)*parpsi1*envpi + (1-parrhoR)*parpsi2*envy - (1-parrhoR)*parpsi2*exvg + exvmp;
envR - (1-parrhoR)*parpsi1*envpi - (1-parrhoR)*parpsi2*envy = parrhoR*envR(-1) - (1-parrhoR)*parpsi2*exvg + exvmp;

[name='4. Law of motion for exogenous spending shock process']
exvg = parrhog*exvg(-1) + shg;

[name='5. Law of motion for technology shock process']
exvz = parrhoz*exvz(-1) + shz;

[name='6. Law of motion for monetary policy shock process']
exvmp = parrhomp*exvmp(-1) + shR;

% Measurement Equations

[name='6. Measurement equation for output']
obsgry = pargammaQ + 100*envy - 100*envy(-1) + 100*exvz;

[name='7. Measurement equation for inflation']
obspi = parpiA + 400*envpi;

[name='8. Measurement equation for nominal interest rate']
obsR = parpiA + parrA + 4*pargammaQ + 400*envR;
end;

resid;
steady;
check;

estimated_params;
stderr shg, inv_gamma_pdf, 0.0125, 0.0066;
stderr shz, inv_gamma_pdf, 0.0063, 0.0033;
stderr shR, inv_gamma_pdf, 0.0050, 0.0026;
partau, gamma_pdf, 2, 0.5;
parkappa, uniform_pdf, , , 0, 1;
parrhoR, uniform_pdf, , , 0, 1;
parpsi1,gamma_pdf,1.5,0.25;
parpsi2,gamma_pdf,0.5,0.25;
parrhog, uniform_pdf, , , 0, 1;
parrhoz, uniform_pdf, , , 0, 1;
parrA,,gamma_pdf,0.5,0.5;
parpiA,gamma_pdf,7,2;
pargammaQ,normal_pdf,0.4,0.2;
end;

varobs obsgry obspi obsR;

%Use this command to simulate the model
stoch_simul(irf=0,nocorr,nomoments);

%Use this command to compare the value of the log posterior with my code
%estimation(nograph,datafile=ssnkf_data_2001,first_obs=3,mh_replic=0,mh_nblocks=1,mode_compute=6);
%estimation(nograph,datafile=ssnkf_data_2007,first_obs=3,mh_replic=0,mh_nblocks=1,mode_compute=6);
%estimation(nograph,datafile=ssnkf_data_2020,first_obs=3,mh_replic=0,mh_nblocks=1,mode_compute=6);

%Use this command to get values of the parameters, the MH proposal distribution variance matrix, and the log posterior kernal at the mode of the log posterior kernel and run the estimation
%estimation(datafile=dsge1_data,first_obs = 1,mh_replic=100000,mh_nblocks=1,mh_drop=0.5,mode_compute=6);






