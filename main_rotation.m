delete(instrfindall)

s1 = serial('COM4');
s2 = serial('COM3');

set(s1,'BaudRate',115200,'DataBits',8,...
    'Parity','none','StopBits',1,'FlowControl','none');

set(s2,'BaudRate',115200,'DataBits',8,...
    'Parity','none','StopBits',1,'FlowControl','none');

fopen(s1);
fopen(s2);

fprintf(s1,'SYST:REM');
fprintf(s2,'SYST:REM');

fprintf(s1,'MODE DC');
fprintf(s2,'MODE DC');

fprintf(s1,'INSTrument:COUPle NONE');
fprintf(s2,'INSTrument:COUPle NONE');

fprintf(s1,'OUTP 1');
fprintf(s2,'OUTP 1');

exit = 1;
count = 0;

%% H, UY 코일 파라미터

rh = 0.2;
ruy = 0.17;

Nh = 448;
Nuy = 370;

Rh = 8.873;
Ruy = 8.869;

mu0 = 4*pi*1e-7;

%% Joy-Con 버튼 변수

before_button = 0;
after_button = 0;

while exit == 1

    joy = jst;

    % Joy-Con 데이터 확인
    if numel(joy) < 5 || any(~isfinite(joy))
        error('Invalid Joy-Con input');
    end

    % B 버튼 ON/OFF
    if joy(5) == 2
        after_button = 1;
    elseif joy(5) == 0
        after_button = 0;
    end

    if before_button == 0 && after_button == 1
        count = count + 1;
    end

    before_button = after_button;

    % START 버튼 종료
    if joy(5) == 512
        exit = 0;
        break;
    end

    %% 자기장 계산

    Bh = joy(1)*0.002;
    Buy = joy(2)*0.002;

    %% 전류 계산

    Ih = 2*rh*Bh/(mu0*Nh);
    Iuy = 2*ruy*Buy/(mu0*Nuy);

    %% 전압 계산

    Vh = Rh*Ih;
    Vuy = Ruy*Iuy;

    %% 자기장 ON/OFF

    if mod(count,2) == 0

        Bh = 0;
        Buy = 0;

        Vh = 0;
        Vuy = 0;

    end

    %% 데이터 출력

    fprintf('JOY = %.2f %.2f %.2f %.2f %.2f\n',joy);
    fprintf('COUNT = %d\n',count);

    fprintf('B = %.6f %.6f\n',Bh,Buy);
    fprintf('V = %.6f %.6f\n',Vh,Vuy);

    pause(0.05);

    %% 회전 출력

    fprintf(s1,'INSTrument:NSELect1');
    fprintf(s1,['VOLTage',num2str(Vh)]);

    fprintf(s2,'INSTrument:NSELect1');
    fprintf(s2,['VOLTage',num2str(Vuy)]);

end

%% 회전 종료

% H 코일 전압 0
fprintf(s1,'INSTrument:NSELect1');
fprintf(s1,'VOLTage0');

% UY 코일 전압 0
fprintf(s2,'INSTrument:NSELect1');
fprintf(s2,'VOLTage0');

% 출력 OFF
fprintf(s1,'OUTP 0');
fprintf(s2,'OUTP 0');

% 로컬 제어
fprintf(s1,'SYST:LOC');
fprintf(s2,'SYST:LOC');

% 통신 종료
fclose(s1);
fclose(s2);

delete(s1);
delete(s2);

clear s1 s2;