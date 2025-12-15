{-# LANGUAGE OverloadedStrings #-}
module Database.Model where

import Data.Text (Text)
import Data.Time (Day, UTCTime)

-- Data models for the database entities

data Department = Department
    { deptId :: Maybe Int
    , deptName :: Text
    , deptCode :: Text
    } deriving (Show, Eq)

data Author = Author
    { authorId :: Maybe Int
    , authorName :: Text
    , authorEmail :: Maybe Text
    , authorDeptId :: Maybe Int
    } deriving (Show, Eq)

data ResourceType = ResourceType
    { typeId :: Maybe Int
    , typeName :: Text
    , typeDescription :: Maybe Text
    } deriving (Show, Eq)

data Resource = Resource
    { resourceId :: Maybe Int
    , resourceName :: Text
    , resourceAuthorId :: Maybe Int
    , resourceAnnotation :: Maybe Text
    , resourceTypeId :: Maybe Int
    , resourcePurpose :: Maybe Text
    , resourceOpenDate :: Maybe Day
    , resourceUsagePeriod :: Maybe Int
    , resourceConditions :: Maybe Text
    } deriving (Show, Eq)

data NetworkAddress = NetworkAddress
    { addrId :: Maybe Int
    , addrResourceId :: Int
    , addrUrl :: Text
    , addrProtocol :: Text
    , addrIsPrimary :: Bool
    } deriving (Show, Eq)

data User = User
    { userId :: Maybe Int
    , userName :: Text
    , userEmail :: Text
    , userRole :: Text
    , userDeptId :: Maybe Int
    } deriving (Show, Eq)

data ResourceUser = ResourceUser
    { ruId :: Maybe Int
    , ruResourceId :: Int
    , ruUserId :: Int
    , ruAccessGrantedDate :: Day
    , ruAccessLevel :: Text
    , ruNotes :: Maybe Text
    } deriving (Show, Eq)

data UsageStatistic = UsageStatistic
    { statId :: Maybe Int
    , statResourceId :: Int
    , statUserId :: Maybe Int
    , statAccessDate :: UTCTime
    , statDurationMinutes :: Int
    , statActionType :: Text
    , statIpAddress :: Maybe Text
    } deriving (Show, Eq)

