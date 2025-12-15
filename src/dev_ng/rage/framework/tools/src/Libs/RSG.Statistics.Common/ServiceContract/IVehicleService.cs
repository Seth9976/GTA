using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.ServiceModel;
using System.Text;
using System.ServiceModel.Web;
using RSG.Statistics.Common.Dto.GameAssets;
using RSG.Statistics.Common.Dto;
using RSG.Statistics.Common.Dto.GameAssetStats;

namespace RSG.Statistics.Common.ServiceContract
{
    /// <summary>
    /// 
    /// </summary>
    [ServiceContract]
    [XmlSerializerFormat]
    public interface IVehicleService : IGameAssetServiceBase<VehicleDto, VehicleDtos>
    {
    } // IVehicleService
}
