@ECHO OFF
REM GEMSCHR EIN/AUS - Bildschirmschriften (GDOS) fuer GEM-Programme ein- oder
REM ausschalten. Eingeschaltet laedt jedes Programm, das Schriften anfordert
REM (Paint, SCHRIFT.APP), alle Groessen in den Speicher: rund 90 KB weniger.
IF "%1"=="EIN" GOTO EIN
IF "%1"=="ein" GOTO EIN
IF "%1"=="AUS" GOTO AUS
IF "%1"=="aus" GOTO AUS
ECHO Aufruf: GEMSCHR EIN  oder  GEMSCHR AUS
GOTO ENDE
:EIN
IF NOT EXIST C:\GEMAPPS\FONTS\NUL MD C:\GEMAPPS\FONTS
COPY C:\GEMAPPS\SCHRIFT\*.VGA C:\GEMAPPS\FONTS >NUL
IF EXIST C:\GEMAPPS\FONTS\VGAFSTR.INF DEL C:\GEMAPPS\FONTS\VGAFSTR.INF
ECHO Schriften eingeschaltet.
GOTO ENDE
:AUS
IF EXIST C:\GEMAPPS\FONTS\*.VGA DEL C:\GEMAPPS\FONTS\*.VGA
IF EXIST C:\GEMAPPS\FONTS\VGAFSTR.INF DEL C:\GEMAPPS\FONTS\VGAFSTR.INF
ECHO Schriften ausgeschaltet.
:ENDE
