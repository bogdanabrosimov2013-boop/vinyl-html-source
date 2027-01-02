@echo off
setlocal
set GRADLE_VERSION=8.9
set CACHE_ROOT=%USERPROFILE%\.gradle\orenburg-tv-gradle
set GRADLE_HOME=%CACHE_ROOT%\gradle-%GRADLE_VERSION%
if not exist "%GRADLE_HOME%\bin\gradle.bat" (
  if not exist "%CACHE_ROOT%" mkdir "%CACHE_ROOT%"
  echo Downloading the official Gradle %GRADLE_VERSION% distribution...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$u='https://services.gradle.org/distributions/gradle-%GRADLE_VERSION%-bin.zip'; $z='%CACHE_ROOT%\gradle-%GRADLE_VERSION%-bin.zip'; Invoke-WebRequest -Uri $u -OutFile $z; Expand-Archive -Force $z '%CACHE_ROOT%'; Remove-Item $z"
)
call "%GRADLE_HOME%\bin\gradle.bat" %*
endlocal
