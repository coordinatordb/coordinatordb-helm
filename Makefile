CHART_DIR := charts/coordinatordb
HELM ?= helm

.PHONY: lint template template-cluster template-auth package clean

lint:
	$(HELM) lint $(CHART_DIR) --strict
	$(HELM) lint $(CHART_DIR) --strict -f examples/values-standalone-auth.yaml
	$(HELM) lint $(CHART_DIR) --strict -f examples/values-cluster.yaml
	$(HELM) lint $(CHART_DIR) --strict -f examples/values-s3-tiering.yaml

template:
	$(HELM) template coordinatordb $(CHART_DIR)

template-cluster:
	$(HELM) template coordinatordb $(CHART_DIR) -f examples/values-cluster.yaml

template-auth:
	$(HELM) template coordinatordb $(CHART_DIR) -f examples/values-standalone-auth.yaml

package:
	mkdir -p .cr-release-packages
	$(HELM) package $(CHART_DIR) -d .cr-release-packages

clean:
	rm -rf .cr-release-packages .cr-index *.tgz
