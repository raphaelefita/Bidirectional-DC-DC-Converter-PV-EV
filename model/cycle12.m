function [A,M]=cycle12(p,eta,s)
% 50 us sampled PI. Implicit midpoint averaged L-C stage, signed bus power.
T=50e-6; L=150e-6; C=.001; R=.10312; a=T/(2*L); b=T/(2*C);
wi=2*pi*1000; wv=2*pi*160; i=0;v=400;z=0;y=0;
A=zeros(numel(p)-1,13);n=200;prev=0;resistor=0;maxBrake=0;
for k=1:numel(p)-1
    q=0;h=0;chemical=0;draw=0;loss=0;clip=0;miss=0;rec=0;
    mn=inf;mx=-inf;il=inf;ih=-inf;
    for j=1:n
        pm=p(k)+(p(k+1)-p(k))*((j-.5)/n);
        if pm>=0,P=pm/eta;else,P=pm*eta;end
        if s<40,E=83*(3.4+.0075*(s-20));
        elseif s<50,E=83*(3.55+.005*(s-40));
        elseif s<80,E=83*(3.6+.01*(s-50));
        else,E=83*(3.9+.015*(s-80));end
        [req,low,high]=supervise(E,s,P,v,prev);prev=req;vb=E-.05312*i;err=400-v;
        raw=req/vb+1.8*wv*C/.75*err+z;
        cmd=min(high,max(low,raw));u=L*wi*(cmd-i)+y;
        d=min(.98,max(.02,(vb-u)/v));
        z=z+T*(wv^2*C/.75*err+wv*(cmd-raw));
        y=y+T*(.05*wi*(cmd-i)+wi*(vb-v*d-u));
        % Solve midpoint current and voltage with constant power load.
        dump=shunt(v);J=req/v+dump;
        for it=1:2
            im=(i+a*(E-d*(v-b*J)))/(1+a*R+a*b*d*d);
            vm=v+b*(d*im-J); J=req/vm+dump;
        end
        i=2*im-i;v=2*vm-v;s=s-im*T/3600;
        mn=min(mn,v);mx=max(mx,v);il=min(il,i);ih=max(ih,i);
        resistor=resistor+vm*dump*T;maxBrake=max(maxBrake,max(0,min(0,req)-min(0,P))/eta);q=q+max(pm,0);h=h+max(-pm,0);rec=rec+max(-req,0);
        chemical=chemical+max(-E*im,0);draw=draw+max(E*im,0);
        loss=loss+R*im^2;clip=clip+max(req-P,0);miss=miss+max(P-req,0);
    end
    A(k,:)=[s mn mx il ih [q h rec chemical draw loss clip miss]/n];
end
M=sum(A(:,6:end),1)*.01/36e5;
res=-resistor/36e5+M(5)-M(4)-M(6)-M(1)/eta+M(8)+M(3)-(.5*L*i*i+.5*C*(v*v-400^2))/36e5;
assert(all(isfinite(A),'all') && min(A(:,1))>=20 && max(A(:,1))<=90 && abs(res)<1e-6)
M=[eta A(end,1) min(A(:,2)) max(A(:,3)) min(A(:,4)) max(A(:,5)) M 100*M(4)/M(2) res resistor maxBrake];
end


