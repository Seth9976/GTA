@set titleid=69ff73ad
@set appidprefix=RockstarGamesInc.GrandTheftAutoV
if NOT "%~1"=="" set appidprefix=%appidprefix%-%~1
@set devappidprefix=GTAO
@set appversion=1.0.0.0
@set apppubkey=k2ss7vbb13xte
@set packagefamilyname=%appidprefix%_%apppubkey%
@set fullpackagename=%appidprefix%_%appversion%_neutral__%apppubkey%
@set fullfinalpackagename=%fullpackagename%
@set fullshippackagename=%fullpackagename%
