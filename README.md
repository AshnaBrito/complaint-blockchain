# Blockchain Complaint Registration System
#Steps To Run:

1)
-Terminal 1: npx hardhat node
-Terminal 2: npx hardhat run scripts/deploy.js --network localhost
##NOTE: KEEP BOTH THE TERMINALS RUNNING

2)
-Open metamask extension in google chrome
-create new wallet/open existing wallet
-Click Popular networks -> add custom network
-now in custom network manually add the network by filling the following details....ignore the warnings issued by metamask and save it:
Network Name: Hardhat Local
RPC URL: http://127.0.0.1:8545
Chain ID: 31337
Currency Symbol: ETH
-once you custom create the network,choose it
-now click on account and click add account, choose import account and select private key
-go back to vs code terminal 1 and copy Account #0 private key and paste it to metamask pvt key
-click on import
-now you should be able to see some amount in your wallet/acc


3) open the front end (both citizen and admin) and connect both the pages to metamask before using
