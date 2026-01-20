from robot.libraries.BuiltIn import BuiltIn
from robot.api import logger
import traceback

class MaskVariables:
    def mask_password_variables(self, message):
        try:
            # Get all variables
            variables = BuiltIn().get_variables()
            # Loop through variables to mask
            for var_name in variables:
                if var_name.endswith('password}') and BuiltIn().get_variable_value(var_name) and BuiltIn().get_variable_value(var_name).replace(' ','')!= '':
                    var_value = BuiltIn().get_variable_value(var_name)
                    message = message.replace(var_value, '****')
            
            return message
        except Exception as e:
            logger.error("Not able to mask password variables")
            logger.error(traceback.format_exc())