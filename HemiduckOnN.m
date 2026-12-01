function [ResOnN ] = HemiduckOnN()

FR = 250; % filming rate, fps
FN = ['duck1round1s1xyzpts.csv'
'duck1round3s1xyzpts.csv'
'duck1round3s2xyzpts.csv'
'duck1round3s2xyzpts.csv'
'duck1round3s3xyzpts.csv'
'duck1round3s4xyzpts.csv'
'duck2round1s1xyzpts.csv'
'duck2round1s2xyzpts.csv'
'duck2round1s2xyzpts.csv'
'duck2round1s3xyzpts.csv'
'duck2round1s3xyzpts.csv'
'duck2round1s4xyzpts.csv'
'duck2round1s5xyzpts.csv'
'duck2round2s2xyzpts.csv'
'duck3round1s1xyzpts.csv'
'duck3round1s2xyzpts.csv'
'duck3round1s3xyzpts.csv'
'duck3round1s4xyzpts.csv'
'duck3round1s5xyzpts.csv'
'duck3round2s1xyzpts.csv'
'duck4round1s1xyzpts.csv'
'duck4round1s2xyzpts.csv'
'duck4round1s3xyzpts.csv'
'duck4round1s4xyzpts.csv'
'duck4round1s5xyzpts.csv'
%'duck4round2s1xyzpts.csv'
'duck5round1s1xyzpts.csv'
'duck5round1s3xyzpts.csv'
'duck5round1s4xyzpts.csv'
'duck5round1s5xyzpts.csv'
'duck5round2s1xyzpts.csv'
'duck5round2s2xyzpts.csv'
'duck5round2s5xyzpts.csv'
 ];


frms = [79	126
120	158
49	95
151	196
43	91
58	106
134	173
89	125
185	217
35	80
137	177
50	85
36	73
12	48
76	115
98	134
97	140
89	127
122	166
113	150
49	94
81	114
75	114
117	153
70	106
%152	193
148	194
112	158
138	181
96	140
71	123
133	185
96	143
];




flg = [-1
-1
1
1
1
1
-1
1
1
-1
-1
1
-1
-1
-1
1
-1
1
-1
1
-1
1
-1
1
-1
%1
-1
-1
1
-1
1
-1
-1
];


for i=1:32 
    
     A = xlsread(FN(i,:));
    
    
if flg(i,1)<0   % wrong swimming direction & right foot
        for j=1:3:19
        A(:,j) = A(:,j).*flg(i,1);
        A(:,j+1) = A(:,j+1).*flg(i,1);
        % simming direction > X(+) right foot
        end
    elseif flg(i,1)>0  %Right swimming direction & left foot
        for j=1:3:19
        %A(:,j) = A(:,j).*flg(i,1);
        A(:,j+1) = -A(:,j+1);
        % simming direction > X(+) right foot
        end
end
    % span(:,1:3) = A(:,13:15)-A(:,19:21);
    % a = duckattack2(A(:,10:21), FR);
   
    takestnum = frms(i,2)- frms(i,1) + 1;
    timenorm = linspace(0, 1,takestnum);


    % vecf6 = A(:,10:12) - A(:,13:15);
    % vecf6(:,4) = sqrt(vecf6(:,1).^2+vecf6(:,2).^2+vecf6(:,3).^2);
    % for j = 1:3
    %     vecf6(:,4+j) = vecf6(:,j)./vecf6(:,4);   % conversion to a unit vector ×•×§×˜×•×¨ ×™×—×™×“×”, ×¨×§ ×›×™×•×•×?
    % end
    % 
    % vecf7 = A(:,10:12) - A(:,16:19);
    % vecf7(:,4) = sqrt(vecf7(:,1).^2+vecf7(:,2).^2+vecf7(:,3).^2);
    % for j = 1:3
    %     vecf7(:,4+j) = vecf7(:,j)./vecf7(:,4);   % conversion to a unit vector ×•×§×˜×•×¨ ×™×—×™×“×”, ×¨×§ ×›×™×•×•×?
    % end
    % 
    % 
     [r,c] = size(A);  % the number of Rows (r)  and Columns (c) in A
    % 
    % start2 = mean(A(frms(i,1):frms(i,1)+1,4:6));
    % end2 = mean(A(frms(i,2)-1:frms(i,2),4:6));
    % distans2(1,1:3) = end2-start2;
    % dx = abs(distans2(1,1));
    % dy = abs(distans2(1,2));
    % dz = abs(distans2(1,3));
    % deghor = rad2deg(atan2(dy,dx));
    % deglat = rad2deg(atan2(dz,dx));

    Bl = A(:,1:3) - A(:,4:6); %body lenght vector,    maybey i could do just mean?
    Bl(:,4) = sqrt(Bl(:,1).^2+Bl(:,2).^2+Bl(:,3).^2);   %body lenght scalar
    
    
    for j = 1:3
        Bl(:,4+j) = Bl(:,j)./Bl(:,4);   % conversion to a unit vector ×•×§×˜×•×¨ ×™×—×™×“×”, ×¨×§ ×›×™×•×•×?
    end

    bl(1,1) = nanmean(Bl(:,4));    %×?×?×•×¦×¢ ×?×•×¨×? ×”×‘×¨×•×•×– ×‘×¡×§×?×?×¨
    bl(1,2:4) = nanmean(Bl(:,5:7));  %×?×?×•×¦×¢ ×•×§×˜×•×¨ ×™×—×™×“×” 3 ×?×?×•×¦×¢×™×? ×?×¤×™ ×”×¦×™×¨×™×?
    bl(1,5) = bl(1,1).*bl(1,2);     %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ X
    bl(1,6) = bl(1,1).*bl(1,3);      %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ Y
    bl(1,7) = bl(1,1).*bl(1,4); %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ Z
    %so our Body Center point will be correlated to the axes center

    % to calculate the Str number
    Amp(1,1) = min(A(:,18));    
    Amp(1,2) = max(A(:,18));
    Amp(1,3) = Amp(1,2) - Amp(1,1);   %×”×?×¨×—×§ ×¢×? ×¦×™×¨ Z ×©×? × ×§×•×“×” 7, ×?×”×?×§×¡×™×?×•×? ×?×?×™× ×™×?×•×?

    for k = 1:r  %×?×?×•×¨×? ×›×? ×?×¡×¤×¨ ×”×©×•×¨×•×ª
        Bl(k, 8:10) = A(k, 4:6) + (bl(1, 5:7) ./ 2);      % ×?×¦×™×?×ª × ×§×•×“×ª ×”×?×?×¦×¢ ×?×¤×™ ×?×¤×™ ×”×4×¡×™×¡ ×–× ×6, ×”×•×¡×¤×ª ×?×—×¦×™×ª ×?×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×?×©×•×¨×” 104
        Bl(k, 11:13) = A(k, 1:3) - (bl(1, 5:7) ./ 2);
    
        if and(isnan(A(k,4)) < 1,isnan(A(k,1)))   % no neck but tail
            A(k,22:24) = Bl(k, 8:10);
        elseif and(isnan(A(k,4)), isnan(A(k,1)) < 1) % no tail but neck
            A(k,22:24) = Bl(k, 11:13);
        elseif and(isnan(A(k,4)) < 1,isnan(A(k,1)) < 1)  % both
            A(k,22:24) = (A(k,1:3) + A(k,4:6))./2;
        end
    end


    V = velocity(A(:, 22:24), FR);   % calculate velocity by numerical derivative
    Acce = velocity(V,FR);
    V(:,4) = sqrt(V(:,1).^2+V(:,2).^2+V(:,3).^2);
    Acce(:,4) = sqrt(Acce(:,1).^2+Acce(:,2).^2+Acce(:,3).^2);
    chord = A(:,10:12) - A(:,16:18);    %×?×¨×—×§ ×•×§×˜×•×¨×™ ×0×™×? 5 ×?-7
    chord(:,4) =  sqrt(chord(:,1).^2+chord(:,3).^2);     %×?×¨×—×§ ×¡×§×?×¨×™ ×‘×™×? 5 ×?-7
    chord(:,5:7) = [chord(:,1)./chord(:,4), chord(:,2)./chord(:,4), chord(:,3)./chord(:,4)];
    Cf(:,1:3) = A(:, 16:18) + (chord(:,1:3)./3) ;  % Cf = foot center power

        CfBC(:, 1:3) = Cf(:,1:3) -  A(:,22:24);    % CfBC = foot center of force relative to the body center
        TMT(:,1:3)= A(:,10:12)-A(:,7:9);
        CP(:,1:3) = A(:,16:18)-A(:,22:24);
        CP(:,4) = rad2deg(atan(CP(:,3)./CP(:,1)));
        Vf = velocity(CfBC,FR);  %foot velocity by 2/3 reative to water
        Af = velocity(Vf,FR); % foot acceleration
        BoL(1,1:3) = bl(1,2:4)./sqrt(bl(1,2).^2+bl(1,3).^2+bl(1,4).^2);
    for k=1:r
        Wa(k,1) = acos(dot(BoL(1,1:3),TMT(k,1:3))./sqrt(TMT(k,1).^2+TMT(k,2).^2+TMT(k,3).^2));
        Wa(k,2) = acos(dot([BoL(1,1) BoL(1,3)],[TMT(k,1) TMT(k,3)])./(sqrt(BoL(1,1).^2+BoL(1,3).^2).*(sqrt(TMT(k,1).^2 + TMT(k,3).^2))));
        Wa(k,3) = CP(k,4);
    end

        for d = 2:r
            W(d-1, 1:3) = CfBC(d, 1:3) - CfBC(d-1, 1:3);
            WF(d-1,1) = sqrt(W(d-1,1).^2 + W(d-1,2).^2 + W(d-1,3).^2);
        end
        WBCF = WF;
    for j = 1:3:22       %×”×•×¨×“×” ×?×”× ×ª×•× ×™×? ×?×ª ×?×¨×›×– ×”×’×•×£ ×?×§×‘×?×ª ×”× ×ª×•× ×™×? ×?×¤×™ ×”×’×•×£
        BC(:, j:j+2) = (A(:,j:j+2) - A(frms(i,1), 22:24));    %     for k=1:r
       for k=1:r
        AA(k,j:j+2) = A(k,j:j+2)- Cf(frms(i,1) + 2, 1:3);  %data relative to the position of the foot at stroke initiation????
         %Cf(frms(i,1) +2, 1:3);
        end
    end
    Cf(:,1:3) = Cf(:,1:3)- Cf(frms(i,1) + 2, 1:3);
%     % finding the AoA by assuming no Y motion of the foot   
    Vf(:,4) = sqrt(Vf(:,1).^2+Vf(:,2).^2+Vf(:,3).^2); 
    Vf(:,5:7) = [Vf(:,1)./Vf(:,4), Vf(:,2)./Vf(:,4), Vf(:,3)./Vf(:,4)];  %unit vector of Vf
%     %why only for XZ??

        for d = 2:r
            W(d-1, 1:3) = Cf(d, 1:3) - Cf(d-1, 1:3);
            WF(d-1,1) = sqrt(W(d-1,1).^2 + W(d-1,2).^2 + W(d-1,3).^2);
        end
        WOF = WF;
    for q = 1:r
        AoA(q,1) = 180.*acos(dot([chord(q,1) chord(q,3)],[Vf(q,1) Vf(q,3)])./(chord(q,4).*Vf(q,4)))./pi;    %AoA on XZ
        % span(q,4) = sqrt(span(q,1).^2+span(q,2).^2+span(q,3).^2);
    end    % of the q

    for m =1:r
        Bp(m,1) = 180./pi.*acos(dot(Bl(m,5:7), [Bl(m,5) Bl(m,6) 0])./sqrt(Bl(m,5).^2+Bl(m,6).^2));  % body pitch
    end
BP(1,1) = nanmean(Bp);
    a_aoa = duckattack2(A(frms(i,1):frms(i,2), 10:21), FR);
    ResOnN(i).AoA = a_aoa(:,1);         % AoA in degrees
    ResOnN(i).dihedral = a_aoa(:,2);    % dihedral in degrees
    
    % %% ---- Alpha, Beta, Amp (relative to horizontal) ----
    % TMT vector = IDJ (pt5, cols 10:12) - TMT joint (pt4, cols 7:9)
    % Angle measured in XY (sagittal) plane relative to horizontal [1,0]
    % Alpha = at power phase initiation (first frame)
    % Beta  = at power phase termination (last frame)
    
    % Alpha - find first valid frame
    ResOnN(i).alpha = NaN;
    for f = frms(i,1):frms(i,2)
        if ~any(isnan(A(f, 7:12)))
            TMT = A(f, 10:12) - A(f, 7:9);
            tXY = [TMT(1), TMT(2)];
            ResOnN(i).alpha = acosd(tXY(1) / norm(tXY));
            break
        end
    end
    
    % Beta - find last valid frame
    ResOnN(i).beta = NaN;
    for f = frms(i,2):-1:frms(i,1)
        if ~any(isnan(A(f, 7:12)))
            TMT = A(f, 10:12) - A(f, 7:9);
            tXY = [TMT(1), TMT(2)];
            ResOnN(i).beta = acosd(tXY(1) / norm(tXY));
            break
        end
    end
    
    % Amp = 180 - (alpha + beta)
    ResOnN(i).Amp = 180 - (ResOnN(i).alpha + ResOnN(i).beta);
    %ResOnN(i).dat = [BC(frms(i,1) : frms(i,2),:)]; %data relative to CoM
    ResOnN(i).BC = [BC(frms(i,1) : frms(i,2),:)]; %data relative to CoM
 

    ResOnN(i).V = [V(frms(i,1):frms(i,2), :)]; %,Vf(frms(i,1):frms(i,2),1:4)  % 1-3 swimming speed 4-6 foot speed relative to water
    ResOnN(i).Acceleration = [Acce(frms(i,1):frms(i,2), :)];
    ResOnN(i).CF = [Cf(frms(i,1) : frms(i,2), 1:3),CfBC(frms(i,1) : frms(i,2), 1:3)];   % 1-3 Foot center of force relative to water ,4-6 relative to body
    ResOnN(i).A = [AA(frms(i,1):frms(i,2),:)]; %, Farea(frms(i,1):frms(i,2),:)];
    ResOnN(i).Body_Length = [Bl(frms(i,1) : frms(i,2), :)];
    % ResOnN(i).Foot_vector = [vecf6(frms(i,1) : frms(i,2), :),vecf7(frms(i,1) : frms(i,2), :)];
%     Res(i).aoa = [a(frms(i,1):frms(i,2),1), AoA(frms(i,1):frms(i,2),1)];   % the 3D AoA (from duckattack) and from 2D in the XZ plane
     ResOnN(i).timenorm = timenorm;
%     Res(i).VM = VtMass;
    ResOnN(i).Wa = Wa(frms(i,1):frms(i,2),1:3);
     Vswim = mean(V(frms(i,1):frms(i,2), :));
     Vswim(1,4) = sqrt(Vswim(1,1).^2+Vswim(1,2).^2+Vswim(1,3).^2);
% %     
% %    
    ResOnN(i).BP = BP(1,1);
    ResOnN(i).dat = Amp(1,3);
    ResOnN(i).WOF = nansum(WOF(frms(i,1):frms(i,2),1));
    ResOnN(i).WBCF = nansum(WBCF(frms(i,1):frms(i,2),1));
    % ResOnN(i).Str = Amp(1,3)*freq(i,1)./Vswim(1,4);
     ResOnN(i).Vswim = Vswim(1,4);
%    
% %     ResAmp(i).bl = bl(1,1);
%       ResAmp(i).deghor = deghor(1,1);
%       ResAmp(i).deglat = deglat(1,1);
    clearvars -except ResOnN FN frms i FR freq flg stperiod takestnum time timenorm Time FS
end     % of the i
% spline to normalized time
folder = 'C:\Users\hagar\OneDrive\Desktop\for Phd!\Netta vs Tufted\surface swimming';

save(fullfile(folder, 'HemiduckOnN_results.mat'), ...
     'ResOnN');
end