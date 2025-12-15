// Copyright (c) 2006-2008 The Chromium Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

#include "base/base_paths.h"

#include "base/file_path.h"
#include "base/file_util.h"
#include "base/path_service.h"

namespace ipcbase {

bool PathProvider(int key, FilePath* result) {
  // NOTE: DIR_CURRENT is a special cased in PathService::Get

  FilePath cur;
  switch (key) {
    case ipcbase::DIR_EXE:
      PathService::Get(ipcbase::FILE_EXE, &cur);
      cur = cur.DirName();
      break;
    case ipcbase::DIR_MODULE:
      PathService::Get(ipcbase::FILE_MODULE, &cur);
      cur = cur.DirName();
      break;
    case ipcbase::DIR_TEMP:
      if (!file_util::GetTempDir(&cur))
        return false;
      break;
    default:
      return false;
  }

  *result = cur;
  return true;
}

}  // namespace ipcbase
