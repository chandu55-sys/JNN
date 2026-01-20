*** Settings ***
Documentation       Multiple data set run using DataDriver. Jira-ID: AGKL-659
Suite Teardown      Close All Browsers

Resource            ../../Sample/Datadriver/Support.robot

# Install dependency by running command "pip install -U robotframework-datadriver[XLS]"
# Give excel path and sheet name where data need to be read
Library             DataDriver  ${CURDIR}//TextTricentis.xlsx  sheet_name=Sheet1

*** Test Cases ***
Login with differnet set of data with datadriver
    [Documentation]  Test Objective: To test multiple data set with single test case using datadriver.
    [Tags]  DatadriverTest2
    [Template]  Tricentis login with datadriver

*** Keywords ***
Tricentis login with datadriver
    [Arguments]  ${Tricentis_url}  ${browser}  ${email}  ${password}
    Given User Navigate to Tricentis website    ${Tricentis_url}   ${browser}
    Given I enter email as  ${email}
    Given I enter password as   ${password}
    Click login button


