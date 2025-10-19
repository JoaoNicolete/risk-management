1. Explain the money flow and the information flow in the acquirer market and the role of the main players.

The main players on both of those flows are:

- Cardholder: The customer who purchases something using a payment card.
- Merchant: The business that accepts the card.
- Acquirer: A Financial institution that provides payment services and connects merchants to the card network.
- Issuer: The bank that issued the card. It is responsible for approving transactions and collecting payments.
- Card Network: The intermediary that quotes the transaction information.
- Payment Processor / Gateway: A technology that transmits payment data securely.

### Information Flow:

The information flow transmits communication data and authorization process. It does not transmit money. This flow is real-time.

The flow works as follows:

![Information Flow](lib/assets/Captura%20de%20tela%202025-10-19%20165105.png)

In this flow, the roles of the players are as follows:

- Cardholder: Initiated the transaction.
- Merchant: Sends the payment info for authorization
- Acquires: Receives, routes and authorizes transactions
- Card Network: Routes information and ensures compliance
- Issuer: Approves or declines the transaction

### Money Flow:

After the transaction is authorized, the money is transferred from the cardholder to the merchant. This happens through the network. This flow is async.

![Money Flow](lib/assets/Captura%20de%20tela%202025-10-19%20175005.png)

In this flow, the roles of the players are as follows:

- Cardholder: Ultimately pays for the transaction.
- Merchant: Receives the funds.
- Acquires: Pays the merchant with funds collected from the issuer.
- Card Network: Facilitates interbank settlements.
- Issuer: Provides the funds collected from the cardholder.

2. Explain the difference between acquirer, sub-acquirer and payment gateway and how the flow explained in question 1 changes for these players.

An acquirer is a financial institution licensed by card networks to acquire and settle transactions for merchants. It connects directly with the card network bot on the information flow and the money flow.

A sub-acquirer acts as an intermediate between the acquirer and the merchant, facilitating the acceptance of payment methods by the merchant, especially the small and medium ones. The merchant doesn’t need to sign directly with the acquirer, but the sub-acquirer works under the acquirer's license. It simplifies all the integration and includes onboarding, risk management, and security.
On both the information flow and the money flow, the sub-acquirer is an extra layer between the acquirer and the merchant, so the merchant never communicates with the acquirer directly.

A payment gateway is a technical service provider that assures secure communication from the merchant to the acquirer or sub/acquirer. It adds an extra layer on the information flow, but it does not alter the money flow, as the payment gateway handles data, not funds.

3. Explain what chargebacks are, how they differ from cancellations and what is their connection with fraud in the acquiring world.

Cancellations happen when the cardholder or merchant decides to reverse a transaction, because the product was returned, a billing or transport error or other logistical problems. The merchant issues the order and processes it through the acquirer/sub-acquirer. It’s usually not an indication of fraud.

On the other hand, a chargeback is when the cardholder challenges a transaction through the issuing bank, saying that they do not recognize the transaction. The issuer temporarily returns the cardholder and begins an investigation through the Card Network, which mediates it between the acquirer and the issuer.

Chargebacks can be a big indication of fraud or transaction risk. There are two cases where fraud-generated chargebacks occur: when the cardholder didn’t authorize the transaction, normally due to credit card theft and when the cardholder did authorize the transaction, but issues the chargeback because they regret the purchase, or in order to try to get the product/service and not pay for it (friendly fraud).
