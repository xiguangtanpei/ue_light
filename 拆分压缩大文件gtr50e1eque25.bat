@echo off
chcp 65001 >nul 
setlocal EnableDelayedExpansion

rem 设置要扫描的目录
set "scan_dir=%~dp0"
echo 当前执行目录: !scan_dir!

set  gitignore="!scan_dir!".gitignore

rem  这里写上电脑7zip 的位置
set "zippath=C:/Program Files/7-Zip/7z.exe"


rem  提示后面的操作
echo --------------------------------------------------------------------------------------------
rem  set /p "del_choice=压缩文件后源文件是否删除 ？ (Y/N)?"

set "del_choice=N"
if /i "!del_choice!"=="Y" (
    echo  结果：压缩后源文件会删除。
) else (
    echo  结果：压缩后源文件不删除。
)

echo --------------------------------------------------------------------------------------------

rem  针对git库的做法 
rem set /p "add_git_file=大文件压缩后，源文件是否加入到git忽略文件 ？ (Y/N)?"

set "add_git_file=Y"
if /i "!add_git_file!" == "Y" (
    echo  结果：大文件加入到git 忽略文件 
    type nul > !gitignore!
) else  (
    echo 结果：大文件不加入到git 忽略文件 
)

rem 设置文件大小阈值（50MB）
set "size_threshold=52428800"  

rem 遍历目录下的所有文件
for /r "%scan_dir%" %%f in (*) do (
    set "file=%%f"
    for %%I in ("%%f") do set "size=%%~zI"

    rem 检查文件大小是否超过阈值
    if !size! gtr %size_threshold% (

        rem 获取短文件名（8.3 文件名）
        for %%J in ("%%f") do set "short_file=%%~sfJ"
        set "zip_file=%%~dpnf.7z"
        rem 版本库文件不压缩 也不打印
        call :instring_tolken "!short_file!" "\.git\"

        if  "!onoff!" =="false" (

            echo 要压缩文件： !short_file! 
            echo 拆分的文件: !zip_file!

            rem 切割字符串 写入到gitignore文件
            rem echo 路径修改前： "!short_file!"
            call :is_window_flag  "!short_file!" "1" 
            rem echo 修改路径后 "!NormalPath!"
            set "source_path=!NormalPath!"

            call :is_window_flag  "!scan_dir!" "1" 
            rem echo 当前路径路径情况 : !NormalPath!
            set "des_path=!NormalPath!"

            rem 裁切的路径过程 -- 在验证/bug/教程/解决骨骼缩放验证过程 - 副本.mp4 路径是ok 的 
            call  :string_split_string  "!source_path!"  "!des_path!" "1"
            set "add_gitignore_path=/!GLOBAL_VALUE_InStringSplitPathBat1!"
            rem echo 验证gitignore 路径 : !add_gitignore_path!

            @REM rem 压缩文件并分割成多个部分
            echo 压缩中....
            "%zippath%" a -v25m -mx9 -t7z "!zip_file!" "!short_file!" >nul
            
            if /i "!add_git_file!" == "Y" (
               echo .gitignore 文件写入... 
               echo !add_gitignore_path! >> !gitignore!
            )
            rem 检查压缩是否成功
            if errorlevel 1 (
                echo 文件压缩错误："!file!".
                echo  请确认是否已经有压缩文件存在...
            ) else (
                 echo 压缩完成....
                if /i "!del_choice!"=="Y" (
                    del "!file!"
                    echo  源文件: "!file!" 已经删除 .
                ) 
            )

        )
    )
)

goto :end_go 

:instring_tolken 
set "InString=%~1"
set  "Tokentan=%~2"
set "result=!InString:%Tokentan%=!"
set "onoff=false"
if "%result%" == "%InString%" (
    set "onoff=false"

) else (
    set "onoff=true"
)
exit /b %onoff%




:string_split_string
rem 字符串路径切割 不如 aabbcc  利用 bb    可以切换成两端 最后返回两个变量   
rem  要保证切割token 在字符串中 如果使用开头结尾拆分回 有一个变量返回nul  说明不才
rem  IsLeft 如果是 1 直接拆分 如果 2  拆分字段在 左边  3 拆分字段在右边 
set "InString=%~1"
set  "Token=%~2"
set  "IsLeft=%~3" 

set "Seation1="
set "Seation2="
@REM echo 验证输入 !InString!
@REM echo 验证token !Token!

call  set  "result=%%InString:%Token%=|%%"
for /f "tokens=1* delims=|" %%a in ("%result%") do (

    set  "Seation1=%%a"
    set  "Seation2=%%b"

    @REM echo 验证切割1 !Seation1!
    @REM echo 验证切割2 !Seation2!
)

if  "%IsLeft%" == "2"  (
    set  "Seation1=!Seation1!%Token%"
)
if "%IsLeft%" == "3" (
    set  "Seation2=%Token%!Seation2!"
)

rem  如果拆分是空 返回nul  说明后续不在使用了
if "%Seation1%" == "" (
    set "Seation1=nul"
)
rem  如果 aabb  用bb 拆分 后续就不用了返回就是空 
if  "%Seation2%" == "" (
    set "Seation2=nul"
)

set "endchar=!Seation1:~-1,1!"
if  "!endchar!" == "\" (
    set "endchar=!Seation1:~0,-1!"
) else if  "!endchar!" == "/" (
    set "endchar=!Seation1:~0,-1!"
) else (
    set "endchar=!Seation1!"
)

set "endchar_2=!Seation2:~-1,1!"
if  "!endchar_2!" == "\" (
    set "endchar_2=!Seation2:~0,-1!"
) else if  "!endchar_2!" == "/" (
    set "endchar_2=!Seation2:~0,-1!"
) else (
    set "endchar_2=!Seation2!"
)
set "GLOBAL_VALUE_InStringSplitPathBat1=%endchar%" 
set "GLOBAL_VALUE_InStringSplitPathBat2=%endchar_2%"
exit /b & (
    %GLOBAL_VALUE_InStringSplitPathBat1%
    %GLOBAL_VALUE_InStringSplitPathBat2%
)


:is_window_flag
rem  对于传入的路径是否使用window 风格  \   不是window 风格 / 
rem  主要是使用字符替换功能 falg = 0 window 风格  1 是其他风格 

set  "InString=%~1"
set   "Flag=%~2" 

set  "WindowFlag=\"
set   "OtherFlag=/"
set "result="
if "%Flag%" == "0" (
    call  set  "result=%%InString:%OtherFlag%=%WindowFlag%%%"
) else (
     call  set  "result=%%InString:%WindowFlag%=%OtherFlag%%%"
)
rem 利用go循环转换 
set "NormalPath=!result!"
@REM echo %NormalPath%
@REM echo !result!

if "%Flag%" == "0" (
    :relace_window 
    if not "!NormalPath!" == "!NormalPath:\\=\!" (
        set "NormalPath=!NormalPath:\\=\!"
        goto relace_window
    )
) else  (

    :no_window 
    if not "!NormalPath!" == "!NormalPath://=/!" (
        set "NormalPath=!NormalPath://=/!"
        goto no_window
    )
)
exit /b  & (%NormalPath%)



:end_go 

echo  执行完成！！！
pause