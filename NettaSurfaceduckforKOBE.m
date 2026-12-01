% the data for FN, frms and flg is from the results of the code dataofraz

function [ResOnN, ResOnNV] = NettaSurfaceduckforKOBE()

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
'duck4round2s1xyzpts.csv'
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
152	193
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
1
-1
1
-1
-1
1
-1
1
-1
1
];


for i=1:32  %for mandarins  
   
    fname = strtrim(FN(i,:));
    A = readmatrix(fname);   % במקום xlsread
    % בדיקת בטיחות קטנה (תמיד טוב)
    if frms(i,2) > size(A,1)
        error('File read too short: i=%d file=%s size(A,1)=%d frms_end=%d', ...
        i, fname, size(A,1), frms(i,2));
    end

        for j=1:3:19
        A(:,j) = A(:,j).*flg(i,1);
        % simming direction > X(+) right foot
        end
    
    span(:,1:3) = A(frms(i,1):frms(i,2),13:15)-A(frms(i,1):frms(i,2),19:21);

    %[CL, CD] = GetCoefM(a(:,1));
    takestnum = frms(i,2)- frms(i,1) + 1;
    timenorm = linspace(0, 1,takestnum);
    tstroke = takestnum./250;
    %fullcycle = FS(i,1)./250;
    
    
  
    [r,c] = size(A);  % the number of Rows (r)  and Columns (c) in A
    % Bl = A(:,4:6) - A(:,7:9); %body lenght vector,    maybey i could do just mean?
    % Bl(:,4) = sqrt(Bl(:,1).^2+Bl(:,2).^2+Bl(:,3).^2);   %body lenght scalar
    % 
    % 
    % for j = 1:3
    %     Bl(:,4+j) = Bl(:,j)./Bl(:,4);   % conversion to a unit vector ×•×§×˜×•×¨ ×™×—×™×“×”, ×¨×§ ×›×™×•×•×?
    % end
    % 
    % bl(1,1) = nanmean(Bl(:,4));    %×?×?×•×¦×¢ ×?×•×¨×? ×”×‘×¨×•×•×– ×‘×¡×§×?×?×¨
    % bl(1,2:4) = nanmean(Bl(:,5:7));  %×?×?×•×¦×¢ ×•×§×˜×•×¨ ×™×—×™×“×” 3 ×?×?×•×¦×¢×™×? ×?×¤×™ ×”×¦×™×¨×™×?
    % bl(1,5) = bl(1,1).*bl(1,2);     %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ X
    % bl(1,6) = bl(1,1).*bl(1,3);      %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ Y
    % bl(1,7) = bl(1,1).*bl(1,4); %×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×©×? ×?×•×¨×? ×’×•×£ ×”×‘×¨×•×•×– ×?×¦×™×¨ Z
    % %so our Body Center point will be correlated to the axes center
    % 
    % for k = 1:r  %×?×?×•×¨×? ×›×? ×?×¡×¤×¨ ×”×©×•×¨×•×ª
    %     Bl(k, 8:10) = A(k, 7:9) + (bl(1, 5:7) ./ 2);      % ×?×¦×™×?×ª × ×§×•×“×ª ×”×?×?×¦×¢ ×?×¤×™ ×?×¤×™ ×”×‘×¡×™×¡ ×–× ×‘, ×”×•×¡×¤×ª ×?×—×¦×™×ª ×?×?×?×•×¦×¢ ×”×•×§×˜×•×¨×™ ×?×©×•×¨×” 104
    %     Bl(k, 11:13) = A(k, 4:6) - (bl(1, 5:7) ./ 2);
    % 
    %     if and(isnan(A(k,7)) < 1,isnan(A(k,4)))   % no neck but tail
    %         A(k,25:27) = Bl(k, 8:10);
    %     elseif and(isnan(A(k,7)), isnan(A(k,4)) < 1) % no tail but neck
    %         A(k,25:27) = Bl(k, 11:13);
    %     elseif and(isnan(A(k,7)) < 1,isnan(A(k,4)) < 1)  % both
    %         A(k,25:27) = (A(k,4:6) + A(k,7:9))./2;
    %     end
    % end
    % 
    % 




    V = velocity(A(:, 4:6), FR);   % calculate velocity by numerical derivative
    V(:,4) = sqrt(V(:,1).^2+V(:,2).^2+V(:,3).^2);
    Accel = velocity(V(:,1:3),FR);
    Accel(:,4) = sqrt(Accel(:,1).^2+Accel(:,2).^2+Accel(:,3).^2);
    
    chord = A(:,10:12) - A(:,16:18);    %×?×¨×—×§ ×•×§×˜×•×¨×™ ×;×™×? 5 ×?-7
    chord(:,4) =  sqrt(chord(:,1).^2+chord(:,3).^2);     %×?×¨×—×§ ×¡×§×?×¨×™ ×‘×™×? 5 ×?-7
    chord(:,5:7) = [chord(:,1)./chord(:,4), chord(:,2)./chord(:,4), chord(:,3)./chord(:,4)];
    Cf(:,1:3) = A(:, 16:18) + (chord(:,1:3)./3) ;  % Cf = foot center power
    
   
    %a(:,1) = rad2deg(a(:,1));       %change here to change fig of forces at power phase + AoA
    
    CfBC(:, 1:3) = Cf(:,1:3) -  A(:,4:6);    % CfBC = foot center of force relative to the body center
        TMT(:,1:3)= A(:,13:15)-A(:,10:12);
        % fining the angle from the body center to the tip of digit 3
        CP(:,1:3) = A(:,19:21)-A(:,4:6);
        CP(:,4) = rad2deg(atan(CP(:,3)./CP(:,1)));
%         TMT(:,4) = sqrt(TMT(:,1).^2+TMT(:,2).^2+TMT(:,3).^2);
%         TMT(:,5:7) = TMT(:,1:3)./TMT(:,4);  % unit vetor of the TMT

        Vf = velocity(CfBC,FR);  %foot velocity by 2/3 reative to water
        Af = velocity(Vf,FR); % foot acceleration
    %     BoL(1,1:3) = bl(1,2:4)./sqrt(bl(1,2).^2+bl(1,3).^2+bl(1,4).^2);
    % for k=1:r
    %     Wa(k,1) = acos(dot(BoL(1,1:3),TMT(k,1:3))./sqrt(TMT(k,1).^2+TMT(k,2).^2+TMT(k,3).^2));
    %     Wa(k,2) = acos(dot([BoL(1,1) BoL(1,3)],[TMT(k,1) TMT(k,3)])./(sqrt(BoL(1,1).^2+BoL(1,3).^2).*(sqrt(TMT(k,1).^2 + TMT(k,3).^2))));
    %     Wa(k,3) = CP(k,4);
    % end
    % 
    %     for d = 2:r
    %         W(d-1, 1:3) = CfBC(d, 1:3) - CfBC(d-1, 1:3);
    %         WF(d-1,1) = sqrt(W(d-1,1).^2 + W(d-1,2).^2 + W(d-1,3).^2);
    %     end
    %     WBCF = WF;

    for j = 1:3:19       %×”×•×¨×“×” ×?×”× ×ª×•× ×™×? ×?×ª ×?×¨×›×– ×”×5×•×£ ×?×§×2×?×ª ×”× ×ª×•× ×™×? ×?×¤×™ ×”×9×•×£
        BC(:, j:j+2) = (A(:,j:j+2) - A(:,4:6));     %× ×ª×•× ×™×? ×?×™×—×¡ ×?×4×•×£
        for k=1:r

        AA(k,j:j+2) = A(k,j:j+2)- Cf(frms(i,1) + 2, 1:3);  %data relative to the position of the foot at stroke initiation????
         %Cf(frms(i,1) +2, 1:3);
        end
    end
    chordbybook = 0.062;
    AA = AA/chordbybook;

    vector56 = A(:,10:12) - A(:,13:15);    %×?×¨×—×§ ×•×§×˜×•×¨×™ ×;×™×? 5 ×?-7
    vector56(:,4) =  sqrt(vector56(:,1).^2+vector56(:,3).^2);     %×?×¨×—×§ ×¡×§×?×¨×™ ×‘×™×? 5 ×?-7
    vector56(:,5:7) = [vector56(:,1)./vector56(:,4), vector56(:,2)./vector56(:,4), vector56(:,3)./vector56(:,4)];
    vector58 = A(:,10:12) - A(:,19:21);    %×?×¨×—×§ ×•×§×˜×•×¨×™ ×;×™×? 5 ×?-7
    vector58(:,4) =  sqrt(vector58(:,1).^2+vector58(:,3).^2);     %×?×¨×—×§ ×¡×§×?×¨×™ ×‘×™×? 5 ×?-7
    vector58(:,5:7) = [vector58(:,1)./vector58(:,4), vector58(:,2)./vector58(:,4), vector58(:,3)./vector58(:,4)];
    for l = 1:r
        Tetha(l,1) = acos(dot(vector56(l,5:7),vector58(l,5:7),2));
    end
    tipV = velocity(A(:, 16:18), FR);   % calculate velocity by numerical derivative of pt7
    tipV(:,4) = sqrt(tipV(:,1).^2+tipV(:,2).^2+tipV(:,3).^2);

    for k = 10:3:19
        relate5(:,k:k+2) = A(:,k:k+2) - A(:,10:12);
    end

    % --- CALCULATION OF Cf VECTOR ANGLES IN TWO PLANES ---
    % X = Forward (Swimming direction)
    % Y = Lateral (Side/Depth)
    % Z = Vertical (Up/Down)

    % 1. Define the frame range for the current stroke
    stroke_range = frms(i,1):frms(i,2);
    
    % 2. Get the relative Cf vectors (Foot Center relative to Body Center)
    % CfBC was calculated earlier in your code
    stroke_vectors = CfBC(stroke_range, :);

    % 3. SAGITTAL PLANE (Side View: X and Z)
    % Tracks how the foot moves forward/backward and up/down
    angles_XZ = atan2d(stroke_vectors(:,3), stroke_vectors(:,1));
    
    % 4. HORIZONTAL PLANE (Top View: X and Y)
    % Tracks how much the foot spreads outward (laterally) from the body
    angles_XY = atan2d(stroke_vectors(:,2), stroke_vectors(:,1));

    % 5. Extract Start, End, and Total Sweep for both planes
    % Sagittal (XZ)
    ResOnN(i).Angle_XZ_Start = angles_XZ(1);
    ResOnN(i).Angle_XZ_End   = angles_XZ(end);
    ResOnN(i).Sweep_XZ       = angles_XZ(end) - angles_XZ(1);

    % Horizontal (XY)
    ResOnN(i).Angle_XY_Start = angles_XY(1);
    ResOnN(i).Angle_XY_End   = angles_XY(end);
    ResOnN(i).Sweep_XY       = angles_XY(end) - angles_XY(1);

    % 6. Store full time-series for plotting
    ResOnN(i).Angles_XZ_Full = angles_XZ;
ResOnN(i).Angles_XY_Full = angles_XY;
Vswim = nanmean(V(frms(i,1):frms(i,2), :));
Vswim(1,4) = sqrt(Vswim(1,1).^2+Vswim(1,2).^2+Vswim(1,3).^2)
ResOnN(i).Vswim = Vswim(1,4);
ResOnN(i).A = [AA(frms(i,1):frms(i,2),:)];
ResOnN(i).TETA = [Tetha(frms(i,1):frms(i,2))];
ResOnN(i).Vtip = [tipV(frms(i,1):frms(i,2),4)];
ResOnN(i).timenorm = timenorm;
ResOnN(i).relate5 = [relate5(frms(i,1):frms(i,2),10:21)];
ResOnN(i).BC = [BC(frms(i,1):frms(i,2),:)];

ResOnNV(i).ACC = Accel(frms(i,1):frms(i,2),:);
clearvars -except ResOnN ResOnNV FR FN frms flg 
end