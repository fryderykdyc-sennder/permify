# Permify Schema
schema=$(PWD)/schema.perm


ensure-tenant:
	curl -s -X POST localhost:3476/v1/tenants/create \
		-H "Content-Type: application/json" \
		-d '{ "id": "test-tenant", "name": "test-tenant"}'


schema-generate-without-comments:
	mkdir -p ./.tmp/schema
	# remove all lines starting with "//" (there might be spaces before that) from the schema.perm file
	cat $(schema) | sed '/^[[:space:]]*\/\//d' > ./.tmp/schema/schema.perm


schema-upload:
	make schema-generate-without-comments
	# read the schema.perm file then replace \n with \\n, and put it in a json object with key "schema"
	cat ./.tmp/schema/schema.perm | jq -R -s -c '{schema: .}' > ./.tmp/schema/schema.json
	curl -s -X POST localhost:3476/v1/tenants/test-tenant/schemas/write \
		-H "Content-Type: application/json" \
		-d @.tmp/schema/schema.json > ./.tmp/output
	cat ./.tmp/output
	cat ./.tmp/output | jq -r '.schema_version' > ./.tmp/schema/schema_version_number.txt


insert-tuples:
	curl -X POST http://localhost:3476/v1/tenants/test-tenant/data/write \
		-H "Content-Type: application/json" \
		-d '{ \
			"metadata": {}, \
			"tuples": [ \
				{ \
					"entity": { \
						"type": "organization", \
						"id": "organization_a" \
					}, \
					"relation": "role_b", \
					"subject": { \
						"type": "user", \
						"id": "user_a" \
					} \
				} \
			] \
		}'

check-permission:
	curl -X POST http://localhost:3476/v1/tenants/test-tenant/permissions/check \
		-H "Content-Type: application/json" \
		-d '{ \
			"metadata": { \
				"snap_token": "", \
				"schema_version": "", \
				"depth": 20 \
			}, \
			"entity": { \
				"type": "organization", \
				"id": "organization_a" \
			}, \
			"permission": "role_c", \
			"subject": { \
				"type": "user", \
				"id": "user_a" \
			} \
		}'



