{-# LANGUAGE OverloadedStrings #-}
module Database.Schema where

import Database.MySQL.Simple

-- Database connection configuration
dbConfig :: ConnectInfo
dbConfig = defaultConnectInfo
    { connectHost = "localhost"
    , connectPort = 3306
    , connectUser = "deptuser"
    , connectPassword = "deptpass"
    , connectDatabase = "department_resources"
    }

-- Get database connection
getConnection :: IO Connection
getConnection = connect dbConfig

-- Initialize database (run schema if needed)
initializeDatabase :: IO ()
initializeDatabase = do
    conn <- getConnection
    putStrLn "Connected to database successfully."
    close conn

