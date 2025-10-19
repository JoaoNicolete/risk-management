# Anti-Fraud System (Rails)

This project is a Ruby on Rails API for anti-fraud transaction analysis.

## Contact Information
- Name: João Pedro Nicolete Melo
- Email: joao.nicoletem@gmail.com
- Linkedin: https://www.linkedin.com/in/joao-nicolete/

## Theoretical questions

Refer to this [file](questions.md) for the answers for the theoretical questions.

## Features
- Receives transaction data via REST endpoint
- Approves or rejects transactions based on:
	- Too many transactions in a row
	- High transaction amount in a period
	- Previous chargeback for the user
- Uses PostgreSQL for data storage

## Setup

1. Install Ruby and Rails (see `.tool-version` for versions)
2. Install PostgreSQL and ensure it is running
3. Install dependencies:
	 ```
	 bundle install
	 ```
4. Create and migrate the database:
	 ```
	 rails db:create
	 rails db:migrate
	 ```
5. Start the Rails server:
	 ```
	 rails server
	 ```

## API Usage

POST `/transactions`

Example payload:
```
{
	"transaction_id" : 2342357,
	"merchant_id" : 29744,
	"user_id" : 97051,
	"card_number" : "434505******9116",
	"transaction_date" : "2019-11-31T23:16:32.812632",
	"transaction_amount" : 373,
	"device_id" : 285475
}
```

Example response:
```
{
	"transaction_id" : 2342357,
	"recommendation" : "approve"
}
```

## Run tests
- Run `bundle exec rspec`

---
