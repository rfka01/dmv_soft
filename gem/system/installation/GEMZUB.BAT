@ECHO OFF
IF "%1"=="AUS" GOTO AUS
IF "%1"=="aus" GOTO AUS
IF "%1"=="EIN" GOTO EIN
IF "%1"=="ein" GOTO EIN
ECHO Aufruf: GEMZUB AUS   Zubehoer abschalten (mehr Speicher, z.B. fuer Paint)
ECHO         GEMZUB EIN   Zubehoer wieder einschalten
ECHO Zubehoer: Uhr und Kalender, Rechner, Notizblock (zusammen etwa 11 KB).
ECHO GEM laedt hoechstens drei Zubehoere und nur, solange einem Programm
ECHO 206 KB bleiben; was nicht passt, fehlt im Menue.
GOTO ENDE
:AUS
REN C:\GEMAPPS\GEMSYS\*.ACC *.AC_
ECHO Zubehoer abgeschaltet.
GOTO ENDE
:EIN
REN C:\GEMAPPS\GEMSYS\UHR.AC_ UHR.ACC
REN C:\GEMAPPS\GEMSYS\RECHNER.AC_ RECHNER.ACC
REN C:\GEMAPPS\GEMSYS\NOTIZ.AC_ NOTIZ.ACC
ECHO Zubehoer eingeschaltet.
:ENDE
