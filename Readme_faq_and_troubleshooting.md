# FAQ and Troubleshooting

The intent of this page is to document commonly seen issues and recommended troubleshooting techniques.

Questions and suggestions should be posted in [XENA \ Test Automation](https://teams.microsoft.com/l/channel/19%3a41e2f92026a549ad90acdee9cd70b420%40thread.skype/Test%2520Automation?groupId=adf640ea-96d3-42bb-a442-3860b199e844&tenantId=3ac94b33-9135-4821-9502-eafda6592a35) Teams channel. For more info on the XENA Open DevOps program please refer to the https://info.xena.dev website.

## Issues with XRay Uploader

If the XRay uploader is enabled, and yet your tests are not being uploaded to JIRA, please make sure:

- The Test Case in JIRA is linked to the Story, if updating.
- The Test Case name in your script matches exactly that of the Test Case name as it is in JIRA (if updating).
- Test Case names don't contain special characters such as "/" or "\". Avoid more than one "-" in the name.
- The story ID is specified in your test file Suite Documentation. E.g.

    ```robot
    Documentation     Example doc Jira-ID: AEHE-2674
    ```

- If uploading via JPM, ensure the `credentialsId` parameter specifies the Jenkins Id for the service account user and that it has Scrum team access to the Jira space. Also, if `uploadResultStyle` is specified, ensure that it is set as `uploadResultStyle: appdevtools`.
- If the log message indicates access issues, e.g. 401 Authentication Denied, 403 Forbidden, etc, ensure that the user you are inputting in the command has Scrum Team access to the Jira project. If the user has the correct access role and the issue persists, see the 'Reset Captcha for Jira' section below.

If you try to update a test case that is in 'Completed' state, you will see a message like this:

!>"statusCode":400,"message":"Issue is not in editable state, Please make sure your mentioned issue to editable state","errordata":{"customfield_11404":"Field 'customfield_11404' cannot be set. It is not on the appropriate screen, or unknown."

You can ignore this message in Jenkins logs if you are executing the same tests repeatedly via JPM pipeline and do not require the tests to be updated. However, if you wish to update tests that are in 'Completed' state, you can only do so by manually reopening the test case(s), and once a test is reopened it can only go back to 'Completed' state with manual approval.

## Issues with qTest Uploader

If the qTest uploader is enabled, and yet your tests are not being uploaded, please make sure:

- The Test Case name in your script matches exactly that of the Test Case name as it is in qTest (if updating).
- Test Case names don't contain special characters such as "/" or "\". Avoid more than one "-" in the name.
- If uploading via JPM, ensure the `credentialsToken` parameter specifies the Jenkins Id for the service account user and that it has access to create test cases in the qTest project. Ensure the correct token for the qtest environment is used - the token will be different between Dev (dev-manager.qtest.jnj.com) and Prod (manager.qtest.jnj.com) environments.
- If the API response message shows 500 Internal Server issue, an error message should be displayed to help narrow down the issue with the payload. If there is no message, refer to the list of parameter options to pass to the uploader commands in case some extra parameter is required, e.g. you may need to specify `-qlev` parameter and a value for your project for Test Level, if 'ST' field does not exist in the dropdown menu.

If you try to update a test case that is in 'Completed' state, you will see a message like this:

!>"Test is in completed state - unable to proceed"

You can ignore this message in Jenkins logs if you are executing the same tests repeatedly via JPM pipeline and only want the test executions to be created. However, if you wish to update test cases that are in 'Completed' state, you can only do so by manually reopening the test case(s), and once a test is reopened it can only go back to 'Completed' state with manual approval.

### Reset Captcha for Jira

If you see '403 Forbidden', 'Authentication Denied', or '502 Bad Gateway' message in the uploader logs, you should rule out that access for the user has been blocked by CAPTCHA by navigating to https://appdevtools.jnj.com/Support (logged in as the user used to upload to Xray) and selecting 'Reset Captcha for Jira'.

## Web test execution on docker using JPM

**Issue**: Error message
WebDriverException: Message: unknown error: Chrome failed to start: crashed.
(unknown error: DevToolsActivePort file doesn't exist)

**Solution**:
A common issue (especially in Jenkins/docker) is when user does not have global options passed to their `Open Browser` keyword (see example in Support_Web.robot):

```robot
Open Browser     ${url}   ${browser}   options=${global_browser_options}
```

If the global_browser_options is missing then the user will see the error mentioned above.

!> Ensuring the `Setup highest level suite` keyword is always executed by default in your tests (this will be the case as long as the original `Tests/__init__.robot` file from the template folder is kept as-is in your project), then it will check for docker environment and set the ${global_browser_options} accordingly. You just need to make sure your 'Open Browser' keyword contains that variable as the options value, as shown in the example above.

## Identifying Xpaths

1. To identify xpath right click on chrome browser and click Inspect.
2. Then click on the element you want to click and click Inspect.
3. Take the mouse cursor on the right window to the point highlighted in the code.
4. Right click and select Copy → Copy Xpath.

## Adding Web test support for federated login

**Issue**: Running test locally on J&J web applications typically logs in user by default when executing on the J&J network, but when executing in Jenkins, the login is required (unless SSO login is disabled).

**Solution**:
Create a keyword to login with the specified user, e.g. 'Submit SSO username and password' as shown below,

```robot
Submit SSO username and password
    Input text        ${wvar('username_sso_textbox')}     ${sso_username}
    Input password    ${wvar('password_sso_textbox')}     ${sso_password}
    Capture page screenshot
    Click element     ${wvar('login_sso_button')}
```

then after your `Open Browser ...` keyword, add logic to check whether the login window appears, entering the credentials if so, and skipping the keyword if not:

```robot
${login_window}=  Run keyword and return status
...  Wait until element is visible  ${wvar('username_sso_textbox')}  10
Run keyword if  ${login_window}  Submit SSO username and password
````

The ${wvar('username_sso_textbox')}, ${wvar('password_sso_textbox')} and ${wvar('login_sso_button')} elements should be added to the Data/Web/Dev/xpaths.py file:

```xpaths.py
#SSO login
username_sso_textbox = '//*[@id="username"]'
password_sso_textbox = '//*[@id="password"]'
login_sso_button = '//*[@id="signOnButton"]'
```

The credential values to use for login are passed as follows:

- In Jenkins **JPM regressionTest stage**, add overridingProperties credentials:

    ```yaml
      regressionTest:
        enabled: true
        type: robot-framework
        projectTestFolder: test/robot
        jiraProjectKey: AAAA  # JIRA Project Key
        credentialsId: jira  # Jenkins SA credentialsId with access to the JIRA.
        overridingProperties:
          itags: "Regression"
          credentials:
            - credentialsId: jira   # Jenkins user ID whose username and password will be passed to the variables below
              type: usernamePassword
              usernameVariable: sso_username   #  variable name to store username credential of the Jenkins ID (will become global variable in robot test)
              passwordVariable: sso_password   #  variable name to store password credential of the Jenkins ID (will become global variable in robot test)
    ```

    The `overridingProperties.credentials.credentialsId` value should be existing Credential ID in Jenkins. By passing 'type: usernamePassword' in the configuration, the username of the Jenkins credential ID will be passed to the variable 'sso_username' and the password of the Jenkins ID will be passed to the 'sso_password' variable. These variables will be passed to the robot tests as global variables, and by calling those variables in the `Submit SSO username and password` keyword as ${sso_username} and ${sso_password}, the Jenkins ID username and password values should get inputted in the SSO login window.

!>  For service account SSO access in Jenkins, you will need to request for the service account to be able to log into an application, as it is not provided by default - see [Single Sign On](https://confluence.jnj.com/display/AAXG/Single+Sign+On) Confluence page for guidance.

- For **local execution**, federated login usually happens automatically when the user is on the J&J network, but for executing in local docker, you can pass the username and password values in the execution command as follows:

    ```python
    python Execution/driver.py -i web_login -vars sso_username:'my_username' sso_password:'my_password'
    ```

    Whenever the ${sso_username} and ${sso_password} variables are found, they will be substituted with the values passed in the command.

## Adding options to chrome browser e.g. incognito mode

**Issue**: Users need to add an option to chrome browser for e.g. running the test in incognito mode.

**Solution**:
There are 2 ways if running tests locally. You can either update to add the options to existing global browser options or pass in a complete list of options and they will be added to your browser.

```robot
Open a test browser
    ${options}=     Create options for chrome browser from list     --incognito
    Log to console      ${options}
    Open Browser    ${wvar('calculator_url')}    ${browser}    options=${options}
```

Or:

```robot
Open a test browser
    ${options}=     Add options to global browser options from list     --incognito
    Log to console      ${options}
    Open Browser    ${wvar('calculator_url')}    ${browser}    options=${options}
```

!> For Jenkins executions, the options passed will need to include the options for linux execution as described in ${global_browser_options} in 'Web test execution on docker using JPM' section above, to avoid chrome crash issues.

## Selenium Robot Recorder

For testers in web space, they can use this plugin on eclipse to quickly generate Robot Scripts for the flow that they want to automate.

They can use a utility called Robot Corder to record the flow for robot scripts very similar to how we can do so using firebug for selenium on firefox.

To install it navigate to https://chrome.google.com/webstore/detail/robotcorder/ifiilbfgcemdapeibjfohnfpfmfblmpd and install it on your chrome browser.

### Recording Scripts

Click on the robot corder icon on the chrome browser and then start clicking and recording the script. At the end you can click the icon again. Stop the recording and copy paste the script to your robot files.

Please make sure no hard coded xpath are copied this way and the data is later substituted to be used in the data folder.

## Robot Framework Tidy

The robot framework code can be tidy up using driver script. This can clean up the whole robot framework code base to a readable format. To execute cleanup from command line execute:

```commandline
python test/Execution/driver.py --tidy
```

## Robot Framework Lint

This reviews the open robot framework file and helps improve the code base.

### Install Robotframework lint module

```commandline
pip3 install robotframework-lint
```

To check a particular file execute:

```commandline
rflint <robot filepath>
```

To check the .robot files in a particular folder execute:

```commandline
rflint -r <robot dirpath>
```

Linting should be executed before sending the code for review and should get a high score of over 90% before the code is accepted into code repository. Linting can also be run through Jenkins pipeline to stop code being merged to dev environment if lint target fails.

## Dryrun

Dryrun is a concept from robot framework where the tests are executed without actually executing the implementation. Dry run only checks that the keywords are defined for the test without actually running the test. This helps in creation of tests where a quick dryrun may give us an Output.xml file which we can use to create tests into XRay.

To execute dryrun:

```commandline
python test/Execution/driver.py --dryrun
```

## Getting a Masked Password

Inputting paswords in your tests can be done with [Appium](http://serhatbolsu.github.io/robotframework-appiumlibrary/AppiumLibrary.html) for Mobile and [Selenium](https://robotframework.org/SeleniumLibrary/SeleniumLibrary.html) for web.

Robot Framework Input Password is the same as Input Text. The only difference is that the password is not logged in robot logs.

You can use either however, Input Text is probably the better option. Test data should not be hidden. And a test account password is not sensitive data.

Passwords used in automation test are not private and should be shown in the logs for SQA approval/validation.

Input Text into a password field should get masked on the client which you can check for with something like below:

``` python
 @keyword('Check Password Is Masked')
def Check_Password_Is_Masked(self, password):
    """
    Takes a password. Ensures all characters are masked.
    
    Like the following:
    | Check Password Is Masked |  password |
    """
    mask = Set(u"•")
    if not Set(password).issubset(mask):
        raise Exception('Password ' + password + ' was not masked correctly.')
```

## Checking timings of Keyword Calls

There are a few python scripts that have been created to give you feedback on how long your keywords are taking to execute.

This can be useful to see if there any any obvious keywords taking too long and maybe the test can be refactored.

The best one seems to be https://bitbucket.org/robotframework/robottools/src/master/keywordtimes/

Also there is https://github.com/laurentbristiel/elapsed_by_keyword

Both are easy to execute against your Output.xml.

There are more possibly useful tools here https://bitbucket.org/robotframework/robottools

## Speeding up Execution on Mobile devices

***Before you spend time speeding up your execution times. Restart your Appium server and see if that has a positive impact.**

#### Screenshots

**It seems that the biggest impact to speed of execution is taking screenshots.**

You can use one of the methods mentioned above to measure your Capture Screenshots execution time.

For the most part you would only require screenshots during formal execution like SIT. In CI/Regression or development you do not typically require screenshots, can turn off `takeScreenshots`. 

#### Desired Capabilities
You can also try extra desired capabilities...
- ``` ...  ignoreUnimportantViews=${True} ```
    Calls the setCompressedLayoutHierarchy() uiautomator function.
    This capability can speed up test execution, since Accessibility commands will run faster ignoring some elements.
    The ignored elements will not be findable, which is why this capability has also been implemented as a toggle-able setting as well as a capability. Defaults to false

- ```...  disableAndroidWatchers=${True}```
    Disables android watchers that watch for application not responding and application crash, this will reduce cpu usage on android device/emulator.
    This capability will work only with UiAutomator and not with selendroid, default false.
    On iOS (Endeavour) automation these caused issues on certain screen.

More are listed here https://appium.io/docs/en/writing-running-appium/caps/

## Change the console output width

Robot framework will log certain messages to the console. Including test name and progress with a 76 char limit.

However, you can change this with -W/–consolewidth flag. -W 150

If you are using Driver.py you need to add in a new option like you would any other...

For instance…

```python
parser.add_argument("-W", "--consolewidth", help="Width of the monitor output.", default=default_consolewidth)
…
def set_consolewidth(self):
        """
        Sets the Robot console display width.
        """
        self.command += self.add_option("consolewidth", self.consolewidth)
```

## Parallel test execution

Tests are executed parallely by default in the Robot Framework. If the user intends to execute the tests sequentially or in a defined number of threads user needs to pass the extra parameter -setmax <number>.
We use pabot to execute the tests in parallel and it then depends on the number of cores that the test machine has and that many max threads are then created to execute the tests.
Pabot by default creates threads at suite level e.g. at the test file level. If the user intends to parallelize the tests at test level then an extra parameter -testsplit should be added to the run configuration for driver.py

## Helpful Links for Robot Framework libraries

| Library             | Link                                                                                          |
| ------------------- | --------------------------------------------------------------------------------------------- |
| Builtin	            | http://robotframework.org/robotframework/latest/libraries/BuiltIn.html                        |
| Collections	        | http://robotframework.org/robotframework/latest/libraries/Collections.html                    |
| Database Library	  | http://franz-see.github.io/Robotframework-Database-Library/api/0.5/DatabaseLibrary.html       |
| Excel Library	      | http://navinet.github.io/robotframework-excellibrary/ExcelLibrary-KeywordDocumentation.html   |
| Operating System	  | http://robotframework.org/robotframework/latest/libraries/OperatingSystem.html                |
| SeleniumLibrary	  | https://robotframework.org/SeleniumLibrary/SeleniumLibrary.html.html                              |
| User Guide	        | http://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html                  |

## Uploading test evidence other than screenshots

Screenshots are automatically processed during test executions to make them available for upload to Xray/qTest. However, for evidence file types other than screenshots, the robot framework test case must be constructed so that the file in question gets copied to the Output folder and logged in the Output.xml file during the test execution. The keywords below show how this can be done:

```robot
${source_path}=  Join path  ${file_directory}  ${filename}
${destination_path}=  Join path  ${OUTPUTDIR}  ..  ..  ${filename}
Copy file  ${source_path}  ${destination_path}
Log <msg src="${filename}">img src="${filename}"</msg>  HTML
```

Note that when adding the html log of the file, as shown in the last step above, make sure to log the file name only, and not the path of the file, as file paths don't work well when added here. The uploader will look for a file with the name ${filename} directly inside the Output directory.

#### Relative paths

Make sure you use a relative path for ${file_directory} path in the example above. The construction of ${destination_path} shows the relative path to use for the Output directory (note that ${OUTPUTDIR} itself points to pabot directory and not the Output directory, so we need to add '..' for parent relative paths). Checkout official robot framework documentation for other relative path options.

## Failed test missing steps

By default, when a robot test execution fails, the remaining test steps are skipped and lower level keywords of the test will be missing from the Output.xml file. When you try to create a new test case in Jira Xray/qTest using such a file, the uploader may complain about missing step components. To prevent this issue, you can execute your tests with added test tag `robot:recursive-continue-on-failure`, which will force the test to continue execution, even if a keyword failure is detected. This should ensure that all steps will be present in the Ouptut.xml file for upload.
