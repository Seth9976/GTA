using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using RSG.Statistics.Common.ServiceContract;
using RSG.Statistics.Common.Dto.GameAssets;
using RSG.Statistics.Common.Config;
using RSG.Services.Common.Clients;
using RSG.Base.Configuration.Services;

namespace RSG.Statistics.Client.ServiceClients
{
    /// <summary>
    /// 
    /// </summary>
    public class MapAreaClient : ConfigAwareClient<IMapAreaService>, IMapAreaService
    {
        #region Constructor(s)
        /// <summary>
        /// 
        /// </summary>
        public MapAreaClient(IServiceHostConfig config)
            : base(config)
        {
        }
        #endregion // Constructor(s)

        #region IMapAreaService Methods
        /// <summary>
        /// 
        /// </summary>
        /// <returns></returns>
        public MapAreaDtos GetAll()
        {
            return ExecuteCommand(() => base.Channel.GetAll());
        }
    
        /// <summary>
        /// 
        /// </summary>
        /// <param name="identifier"></param>
        /// <returns></returns>
        public MapAreaDto GetByIdentifier(string identifier)
        {
            return ExecuteCommand(() => base.Channel.GetByIdentifier(identifier));
        }

        /// <summary>
        /// Updates or creates a list of game assets.
        /// </summary>
        /// <param name="assetId"></param>
        /// <param name="asset"></param>
        /// <returns></returns>
        public void PutAssets(MapAreaDtos dtos)
        {
            ExecuteCommand(() => base.Channel.PutAssets(dtos));
        }
    
        /// <summary>
        /// 
        /// </summary>
        /// <param name="identifier"></param>
        /// <param name="dto"></param>
        /// <returns></returns>
        public MapAreaDto PutAsset(string identifier, MapAreaDto dto)
        {
            return ExecuteCommand(() => base.Channel.PutAsset(identifier, dto));
        }
    
        /// <summary>
        /// 
        /// </summary>
        /// <param name="identifier"></param>
        public void DeleteAsset(string identifier)
        {
            ExecuteCommand(() => base.Channel.DeleteAsset(identifier));
        }
        #endregion // IMapAreaService Methods
    } // MapAreaClient
}
