public with sharing class InterfaceRecyclageAnomalies {
    
    public class ScheduleBatchException extends Exception {
        public override string getMessage(){
            return 'SObject not found, make sure you have correct spelling.';
        }
        public override Exception getCause(){
            return new ScheduleBatchException();
        }
    }

    public class InitBatchException extends Exception {
        public override string getMessage(){
            return 'Field not found in Sobject, make sure you created it.';
        }
        public override Exception getCause(){
            return new InitBatchException();
        }
    }
}