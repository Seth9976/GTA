using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows.Input;

namespace HierarchyBrowser.ViewModel {

    public class RelayCommand: ICommand {

        readonly Func<Boolean> canExecute;
        readonly Action execute;


        public RelayCommand(Action execute): this(execute, null) {
        }

        public RelayCommand(Action execute, Func<Boolean> canExecute) {
            if(execute == null) throw new ArgumentNullException("execute");
            this.execute = execute;
            this.canExecute = canExecute;
        }
 

        public event EventHandler CanExecuteChanged {
            add {
                if(canExecute != null) CommandManager.RequerySuggested += value;
            }
            remove {
                if(canExecute != null) CommandManager.RequerySuggested -= value;
            }
        }

        public Boolean CanExecute(Object parameter) {
            return canExecute == null ? true : canExecute();
        }

        public void Execute(Object parameter) {
            execute();
        }
    }
}
