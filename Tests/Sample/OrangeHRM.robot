*** Settings ***
Documentation     OrangeHRM application tests. Jira-ID: AAAA-125
Suite Setup       Open Orange HRM login page in browser
Suite Teardown    Close All Browsers
Test Setup        Reset the calculator
Force Tags        AAAA-125    Calculator    debug_listener_messages
Resource          Support_Sample.robot

*** Test Cases ***
Addition is tested successfully
    [Documentation]    Test to check Addition on calculator is working correctly
    [Tags]    helloworld2
    Given I enter username as "Admin"
    And I enter password as "admin123"