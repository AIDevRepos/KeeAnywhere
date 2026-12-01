using System.Collections.Generic;
using System.Linq;
using KeeAnywhere.StorageProviders.GoogleDrive;

namespace KeeAnywhere.StorageProviders
{
    public static class StorageRegistry
    {
        static StorageRegistry()
        {
            var d = new HashSet<StorageDescriptor>();

            d.Add(new StorageDescriptor(StorageType.GoogleDrive, "Google Drive", "gdrive", account => new GoogleDriveStorageProvider(account), () => new GoogleDriveStorageConfigurator(false), PluginResources.GoogleDrive_16x16));
            d.Add(new StorageDescriptor(StorageType.GoogleDriveRestricted, "Google Drive (restricted)", "gdrive-r", account => new GoogleDriveStorageProvider(account), () => new GoogleDriveStorageConfigurator(true), PluginResources.GoogleDrive_16x16));

            // Shown in this order (menus, account lists): alphabetically by the displayed name
            Descriptors = d.OrderBy(_ => _.FriendlyName, System.StringComparer.OrdinalIgnoreCase).ToArray();
        }

        public static IEnumerable<StorageDescriptor> Descriptors;
    }
}