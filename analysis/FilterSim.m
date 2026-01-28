n = 0:1:10;

impulse_sig = (n==0);
unit_step = (n>=0);
ramp = (n.* (n>=0));

figure();
subplot(3,1,1);
stem(ramp,n,'filled');

A = 1;
a= 1.5;

exp_sig = A* (a.^n);

subplot(3,1,2);
stem(exp_sig,n,'filled');

A = 1;
omega_0 = 1*pi;

sin_sig = A*sin(omega_0*n + phi);
subplot(3,1,3);
stem(n,sin_sig,'filled');