{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
#if __GLASGOW_HASKELL__ >= 810
{-# OPTIONS_GHC -Wno-prepositive-qualified-module #-}
#endif
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
{-# OPTIONS_GHC -w #-}
module Paths_department_resources (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where


import qualified Control.Exception as Exception
import qualified Data.List as List
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude


#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,1,0,0] []

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir `joinFileName` name)

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath




bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath
bindir     = "/Users/bohdan2004/.cabal/bin"
libdir     = "/Users/bohdan2004/.cabal/lib/aarch64-osx-ghc-9.6.7/department-resources-0.1.0.0-inplace-department-resources"
dynlibdir  = "/Users/bohdan2004/.cabal/lib/aarch64-osx-ghc-9.6.7"
datadir    = "/Users/bohdan2004/.cabal/share/aarch64-osx-ghc-9.6.7/department-resources-0.1.0.0"
libexecdir = "/Users/bohdan2004/.cabal/libexec/aarch64-osx-ghc-9.6.7/department-resources-0.1.0.0"
sysconfdir = "/Users/bohdan2004/.cabal/etc"

getBinDir     = catchIO (getEnv "department_resources_bindir")     (\_ -> return bindir)
getLibDir     = catchIO (getEnv "department_resources_libdir")     (\_ -> return libdir)
getDynLibDir  = catchIO (getEnv "department_resources_dynlibdir")  (\_ -> return dynlibdir)
getDataDir    = catchIO (getEnv "department_resources_datadir")    (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "department_resources_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "department_resources_sysconfdir") (\_ -> return sysconfdir)



joinFileName :: String -> String -> FilePath
joinFileName ""  fname = fname
joinFileName "." fname = fname
joinFileName dir ""    = dir
joinFileName dir fname
  | isPathSeparator (List.last dir) = dir ++ fname
  | otherwise                       = dir ++ pathSeparator : fname

pathSeparator :: Char
pathSeparator = '/'

isPathSeparator :: Char -> Bool
isPathSeparator c = c == '/'
