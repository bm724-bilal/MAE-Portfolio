
clear;
clc;
close all;

%% baseline design

% load, dimensions and mechanical properties
name = 'M42 Steel';
M = 600;
L = 16;
h = 0.45;
b = 0.5;
E = 32e6;
nu = 0.29;
su = 370e3;
KIC = 15e3;
sfatigue = 150e3;
rho = 0.29;
cost = 6;

recyclable = 'Yes';
fresh_water_resistance = 'Acceptable';
machinability = 'Average';

% assumed crack depth and geometry factor
a = 0.04;
Y = 1.12;

% stress and deflection
P = M/L;
I = b*h^3/12;
sigma = M*(h/2)/I;
delta = P*L^3/(3*E*I);

% safety factors
X0 = su/sigma;
KI = Y*sigma*sqrt(pi*a);
XK = KIC/KI;
XS = sfatigue/sigma;

% weight and material cost
weight = rho*L*b*h;
material_cost = weight*cost;

% baseline results
fprintf('\nBASELINE DESIGN: %s\n',name);
fprintf('Deflection = %.3f in\n',delta);
fprintf('Maximum normal stress = %.2f ksi\n',sigma/1000);
fprintf('Strength safety factor = %.2f\n',X0);
fprintf('Fracture safety factor = %.2f\n',XK);
fprintf('Fatigue safety factor = %.2f\n',XS);
fprintf('Weight = %.3f lb\n',weight);
fprintf('Material cost = $%.2f\n',material_cost);
fprintf('Recyclable: %s\n',recyclable);
fprintf('Freshwater resistance: %s\n',fresh_water_resistance);
fprintf('Machinability: %s\n',machinability);

%% improved design

% aisi 4340 properties from granta
name = 'AISI 4340 Steel';
E = 30.5e6;
nu = 0.3265;
sy = 217e3;
KIC = 71.9e3;
sfatigue = 104e3;
rho = 0.284;
cost = 0.889;

recyclable = 'Yes';
fresh_water_resistance = 'Acceptable';
machinability = '31 sfm';

% design variable ranges
L_range = 12:0.5:24;
h_range = 0.375:0.025:0.75;
b_range = 0.375:0.025:0.75;

results = zeros(0,10);

% design iterations
for L = L_range
    for h = h_range
        for b = b_range

            % stress and deflection
            P = M/L;
            I = b*h^3/12;
            sigma = M*(h/2)/I;
            delta = P*L^3/(3*E*I);

            % safety factors
            X0 = sy/sigma;
            KI = Y*sigma*sqrt(pi*a);
            XK = KIC/KI;
            XS = sfatigue/sigma;

            % weight and material cost
            weight = rho*L*b*h;
            material_cost = weight*cost;

            % retain designs meeting all handle requirements
            if delta >= 1 && X0 >= 2 && XK >= 2 && XS >= 1.5

                results = [results;
                    L,h,b,delta,sigma/1000,...
                    X0,XK,XS,weight,material_cost];

            end
        end
    end
end

% organize results
designs = array2table(results,'VariableNames',...
    {'L','h','b','Deflection','Stress_ksi',...
    'X0','XK','XS','Weight','Cost'});

% rank designs by maximum deflection
designs = sortrows(designs,'Deflection','descend');

% display results
fprintf('\nIMPROVED DESIGN: %s\n',name);
fprintf('Total designs tested: %d\n',...
    numel(L_range)*numel(h_range)*numel(b_range));
fprintf('Acceptable handle designs: %d\n',height(designs));

disp('Top 10 designs:');
disp(designs(1:min(10,height(designs)),:));

fprintf('Recyclable: %s\n',recyclable);
fprintf('Freshwater resistance: %s\n',fresh_water_resistance);
fprintf('Machinability: %s\n',machinability);

%% design iteration plot

figure;
scatter(designs.Weight,designs.Deflection,20,'filled');
hold on;
yline(1,'r--','Minimum required deflection');

xlabel('Handle Weight (lb)');
ylabel('Load Point Deflection (in)');
title('Torque Wrench Design Iterations');
grid on;
