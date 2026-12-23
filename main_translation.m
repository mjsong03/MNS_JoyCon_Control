delete(instrfindall)

s1 = serial('COM4');

set(s1,'BaudRate',115200,'DataBits',8,...
    'Parity','none','StopBits',1,'FlowControl','none');

fopen(s1);

fprintf(s1,'SYST:REM');
fprintf(s1,'MODE DC');
fprintf(s1,'INSTrument:COUPle NONE');

fprintf(s1,'OUTP 1');

exit = 1;
count = 0;

%% M, G 코일 파라미터

rm = 0.2;
rg = 0.168;

Nm = 413;
Ng = 479;

Rm = 8.867;
Rg = 8.868;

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

    Bm = joy(3)*0.01;
    Bg = joy(4)*0.01 - 0.0019925;

    %% 전류 계산

    Im = 2*rm*Bm/(mu0*Nm);
    Ig = 2*rg*Bg/(mu0*Ng);

    %% 전압 계산

    Vm = Rm*Im;
    Vg = Rg*Ig;

    %% 자기장 ON/OFF

    if mod(count,2) == 0

        Bm = 0;
        Bg = 0;

        Vm = 0;
        Vg = 0;

    end

    %% 데이터 출력

    fprintf('JOY = %.2f %.2f %.2f %.2f %.2f\n',joy);
    fprintf('COUNT = %d\n',count);

    fprintf('B = %.6f %.6f\n',Bm,Bg);
    fprintf('V = %.6f %.6f\n',Vm,Vg);

    pause(0.05);

    %% 병진 출력

    fprintf(s1,'INSTrument:NSELect2');
    fprintf(s1,['VOLTage',num2str(Vm)]);

    fprintf(s1,'INSTrument:NSELect3');
    fprintf(s1,['VOLTage',num2str(Vg)]);

end

%% 병진 종료

% M 코일 전압 0
fprintf(s1,'INSTrument:NSELect2');
fprintf(s1,'VOLTage0');

% G 코일 전압 0
fprintf(s1,'INSTrument:NSELect3');
fprintf(s1,'VOLTage0');

% 출력 OFF
fprintf(s1,'OUTP 0');

% 로컬 제어
fprintf(s1,'SYST:LOC');

% 통신 종료
fclose(s1);

delete(s1);

clear s1;