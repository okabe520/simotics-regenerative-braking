function simotics_verify(root)
% Reuse the Phase 3 switched plant and FOC on named motor parameters.
res=fullfile(root,'results');
if ~isfolder(res), mkdir(res); end
Rs=2.785; Rr=1.885; np=2; Ts=50e-6;
Lm=98.5796/(2*pi*50);
Ls=Lm+3.349/(2*pi*50);
Lr=Ls;
save(fullfile(root,'parameters.mat'),'Rs','Rr','Lm','Ls','Lr','np','Ts');
wRated=1455*2*pi/60;
initials=[.12,wRated,650,1050e-6,900,0,1; ...
          .0086,wRated,650,1050e-6,900,0,1; ...
          .17,wRated,650,1050e-6,900,0,1; ...
          .12,.75*wRated,650,1050e-6,900,0,1; ...
          .12,wRated,650,525e-6,900,0,1; ...
          .12,wRated,360,1050e-6,300,0,1; ...
          .12,wRated,650,1050e-6,900,2,1; ...
          .12,wRated,650,1050e-6,900,0,4];
nom=initials(1,:);
rows=table();
fixed=[];
for ramp=.15:.10:5.15
    r=one(root,nom,2,ramp,755,25);
    rows=[rows;struct2table(r)]; %#ok<AGROW>
    if r.safe
        fixed=r;
        break
    end
end
assert(~isempty(fixed),'No safe fixed ramp in the search');
refine=fixed.ramp_s;
for ramp=refine+(-.09:.01:-.01)
    r=one(root,nom,2,ramp,755,25);
    rows=[rows;struct2table(r)]; %#ok<AGROW>
    if r.safe && r.stop_s<fixed.stop_s, fixed=r; end
end
fprintf('Fixed-ramp tune complete: %.4f s at %.2f V\n',fixed.stop_s,fixed.peak_V);
% A continuous Vdc override as used for high-inertia ramp-down.
% Predeclare tuning corners to choose a single locked controller.
scores=table();
for mode=[3 4 5]
    for ramp=[.30 .60 1.00]
        for soft=[740 755 765]
            width=25;
            if mode==4, width=.035; end
            r=one(root,nom,mode,ramp,soft,width);
            rows=[rows;struct2table(r)]; %#ok<AGROW>
            if ~r.safe, continue, end
            checks=[one(root,initials(3,:),mode,ramp,soft,width), ...
                one(root,initials(5,:),mode,ramp,soft,width), ...
                one(root,initials(6,:),mode,ramp,soft,width)];
            r.coverage=1+sum([checks.safe]);
            scores=[scores;struct2table(r)]; %#ok<AGROW>
        end
    end
    fprintf('Controller mode %d tuning complete\n',mode);
end
assert(~isempty(scores),'No compared controller stops safely');
writetable(rows,fullfile(res,'tuning.csv'));
writetable(scores,fullfile(res,'selection.csv'));
scores=sortrows(scores,{'coverage','stop_s','peak_V'},{'descend','ascend','ascend'});
best=table2struct(scores(1,:));
writetable(scores(1,:),fullfile(res,'recommended.csv'));
fast=struct('mode',2,'ramp_s',.15,'soft_V',755,'width_or_horizon',25);
choices={fast,fixed,best};
names=["Fast fixed ramp","Tuned fixed ramp","Selected controller"];
summary=table();
for k=1:size(initials,1)
    for j=1:3
        a=choices{j};
        [r,t]=one(root,initials(k,:),a.mode,a.ramp_s,a.soft_V,a.width_or_horizon);
        r.case_id=k;
        r.strategy=names(j);
        summary=[summary;struct2table(r)]; %#ok<AGROW>
        if k==1
            nominalTrace{j}=t; %#ok<AGROW>
        end
    end
end
writetable(summary,fullfile(res,'results.csv'));
plotNominal(res,nominalTrace,names);
disp(summary(:,{'case_id','strategy','stop_s','peak_V','peak_current_A','constraint_code','safe'}));
writeModel(root,best,nom);
fprintf('SIMOTICS_VALIDATED\n');
end

function [p,x,labels]=configuration(root,s,mode,ramp,soft,width)
% The nameplate continuous line RMS rating converts to amplitude-invariant
% alpha-beta vector magnitude for balanced sinusoidal current.
[p,x,labels]=p3_config(root,mode,s(1),s(2),ramp,s(4),s(3),sqrt(2)*4.65,14.0);
p([12 20 23 29 30 32 34])=[565,s(6),s(7),soft,width,s(5),1.0];
p(28)=0.65;
x(6)=0.5*p(11)*p(12)^2;
x(24)=p(12);
end

function [r,t]=one(root,s,mode,ramp,soft,width)
[p,x,labels]=configuration(root,s,mode,ramp,soft,width);
[r,t]=p3_run(p,x,labels,8);
end

function plotNominal(res,traces,names)
f=figure('Visible','off','Position',[40 40 940 680]);
gridLayout=tiledlayout(f,2,2,'TileSpacing','compact');
ax=gobjects(1,4);
for i=1:4, ax(i)=nexttile(gridLayout); hold(ax(i),'on'); grid(ax(i),'on'); end
for k=1:numel(traces)
    t=traces{k};
    t=t(t.time_s>=.10,:);
    t=t(unique([1:8:height(t),height(t)]),:);
    y={30/pi*t.w_rad_s,t.vdc_peak_in_period_V,t.i_within_step_A,t.pbrake_W};
    for i=1:4, plot(ax(i),t.time_s-.10,y{i},'DisplayName',names(k),'LineWidth',1.4); end
end
yline(ax(2),780,'k--','HandleVisibility','off');
yline(ax(2),840,'k:','HandleVisibility','off');
yline(ax(3),sqrt(2)*4.65,'k--','HandleVisibility','off');
yline(ax(4),650,'k--','HandleVisibility','off');
labels=["Motor speed (rpm)","DC-link peak (V)","Stator amplitude (A)","Brake power (W)"];
for i=1:4, ylabel(ax(i),labels(i)); xlabel(ax(i),'Time after stop command (s)'); end
h=legend(ax(1),'Orientation','horizontal');
h.Layout.Tile='south';
title(gridLayout,'Siemens SIMOTICS 2.2 kW / high-inertia load');
exportgraphics(f,fullfile(res,'stopping_trace.png'),'Resolution',140);
close(f);
end

function writeModel(root,a,s)
Simulink.fileGenControl('set','CacheFolder',fullfile(root,'cache'),...
    'CodeGenFolder',fullfile(root,'codegen'),'createDir',true);
file=p3_build_model(root);
[~,name]=fileparts(file);
[p,x,labels]=configuration(root,s,a.mode,a.ramp_s,a.soft_V,a.width_or_horizon);
w=get_param(name,'ModelWorkspace');
assignin(w,'params',p);
assignin(w,'initial_state',x);
set_param(name,'StopTime','8');
save_system(name,file);
[r,t]=p3_run(p,x,labels,8);
simIn=Simulink.SimulationInput(name);
simIn=simIn.setModelParameter('StopTime',sprintf('%.10g',(height(t)-1)*p(7)));
out=sim(simIn);
y=reshape(out.drive_trace.Data,numel(labels),[]).';
assert(size(y,1)==height(t));
maxDiff=max(abs(y-t{:,cellstr(labels)}),[],'all');
assert(r.safe && maxDiff<1e-7);
writetable(table(height(t),maxDiff,r.stop_s,r.peak_V,...
    'VariableNames',{'ticks','max_abs_difference','stop_s','peak_V'}),...
    fullfile(root,'results','simulink_check.csv'));
end
