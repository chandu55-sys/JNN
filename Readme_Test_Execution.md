## Executing tests

J&J Robot Framework contains a wrapper script, Execution/driver.py, which accepts various input parameters and runs the standard 'robot' command to produce output result files. The advantage of this wrapper script is to provide consistency across projects, and the ability to pass different inputs to the same test case, so that the test can be executed with different values and across multiple environments, with the potential to save time on test development.

The full list of supported parameters that can be passed during test execution are as follows:

| Parameter Name  |Description                                                                           | Default Value                 | Required |
|-----------------|--------------------------------------------------------------------------------------|-------------------------------|-----------
| -s              | Test environment ["Dev", "Test", "QA", "Prod"]                                       | Dev                           |          |
| -i              | Test tags to include in execution                                                    | Regression                    |          |
| -e              | Test tags to exclude in execution                                                    |                               |          |
| -o              | Output directory for tests                                                           | Output                        |          |
| -l              | Listener for test logs                                                               | ResultsListener.py            |          |
| -v              | Variable file                                                                        | Access_Data.py                |          |
| -vars           | Variables list for the test, defined in the format varname:value1                    |                               |          |
| -b              | Browser type                                                                         | chrome                        |          |
| -tf             | Test folder                                                                          | Tests                         |          |
| -sof            | Ignore results of tests with these tags if they fail (robot framework > 4.x only)    |                               |          |
| -cc             | Do not delete output directory before test execution                                 |                               |          |
| -rr             | Re-run failed tests                                                                  |                               |          |
| -dr             | Dryrun of tests                                                                      |                               |          |
| -xu             | Create xunit results                                                                 |                               |          |
| -td             | Execute robotidy command on tests                                                    |                               |          |
| -st             | Stop Screenshot taking                                                               |                               |          |
| -gl             | Use global python environment for execution e.g. python build in docker              |                               |          |
| -xof            | Stop test execution on test failure                                                  |                               |          |
| -setmax         | Number of max threads to run in parallel                                             | 0                             |          |

Further parameters for Salesforce test executions:

| Parameter Name  |Description                                                                           | Default Value                 | Required |
|-----------------|--------------------------------------------------------------------------------------|-------------------------------|-----------
| -testsplit      | Split the tests in parallel at test level rather than at suite                       |                               |          |
| -sale           | Identify if the test execution is of type salesforce                                 |                               |          |
| -cd             | cci: Drops into pdb, the Python debugger, on an exception                            |                               |          |
| -cdb            | Drops into the Python debugger right before task start                               |                               |          |
| -cda            | cci: Drops into the Python debugger at task completion                               |                               |          |
| -co             | Connected org for the Salesforce execution                                           |                               |          |

These parameters can passed in the command during local execution and also in the JPM pipeline stage. The corresponding list in JPM is described here:
[**Robot Framework JPM parameters**](https://sourcecode.jnj.com/pages/ASX-NAGH/jpm_shared_lib/develop/browse/docs/#/user-guide/jpm-pipelines/stages/robot-testing?id=supported-manifest-values-for-robot-testing)