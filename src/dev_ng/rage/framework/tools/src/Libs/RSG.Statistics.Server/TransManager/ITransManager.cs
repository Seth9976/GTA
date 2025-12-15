using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using RSG.Statistics.Server.Repository;
using RSG.Statistics.Common.Dto;
using RSG.Statistics.Common.Async;
using RSG.Base.Tasks;

namespace RSG.Statistics.Server.TransManager
{
    /// <summary>
    /// 
    /// </summary>
    public interface ITransManager : IDisposable
    {
        #region Properties
        /// <summary>
        /// Results associated with an asynchronous task.
        /// </summary>
        IAsyncCommandResult AsyncTaskResults { get; }
        #endregion // Properties

        #region Methods
        /// <summary>
        /// Execute an action that doesn't require a return value.
        /// </summary>
        /// <param name="command"></param>
        void ExecuteCommand(Action<Repository.IRepositoryLocator> command);
        
        /// <summary>
        /// Exceute an action that returns a result.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="command"></param>
        /// <returns></returns>
        T ExecuteCommand<T>(Func<IRepositoryLocator, T> command);

        /// <summary>
        /// Execute an action asynchronously.
        /// </summary>
        /// <param name="command"></param>
        /// <returns></returns>
        IAsyncCommandResult ExecuteAsyncCommand<T>(Func<Repository.IRepositoryLocator, IAsyncCommandResult, T> command);
        #endregion // Methods
    } // ITransManager
}
