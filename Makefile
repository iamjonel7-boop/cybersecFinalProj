# ============================================================================
# Makefile for IT Development Plan with Embedded Security - AIT Project
# ============================================================================
# Usage:
#   make all         - Build the complete final PDF (main target)
#   make watch       - Automatically rebuild when files change (requires entr)
#   make clean       - Remove all generated files
#   make list        - Show all source files found
#   make check       - Verify all required sections exist
#   make draft       - Quick build without full LaTeX (faster for review)
#   make help        - Show this help message
# ============================================================================

# ----------------------------------------------------------------------------
# Configuration
# ----------------------------------------------------------------------------

# Project name (used for output files)
PROJECT_NAME = FinalProject_BordadoGanalon_InfoSec

# Main Org file that includes all sections
MAIN_SOURCE = main.org

# Output directory for generated files
BUILD_DIR = build
PDF_DIR = pdf

# Emacs command 
EMACS = emacs

# Pandoc options (if using as alternative to Emacs export)
PANDOC_OPTS = --pdf-engine=xelatex -V geometry:margin=1in -V fontsize=11pt

# Commands
RM = rm -rf
MKDIR = mkdir -p
FIND = find
CAT = cat
ECHO = echo

# ----------------------------------------------------------------------------
# File Discovery - Find all Org files that make up the project
# ----------------------------------------------------------------------------

# Main sections (ordered by numbering)
SECTION_FILES = \
	01_projectContext.org \
	02_scopeAndExecutiveSummary.org \
	03_companyOverview.org \
	05_departmentalStructure.org \
	09_budgetPlan.org \
	10_referencesAndAppendix.org

# Risk assessment sub-files
RISK_FILES = \
	04_riskAssessmentAndAnalysis/riskLog.org \
	04_riskAssessmentAndAnalysis/riskAnalysis.org \
	04_riskAssessmentAndAnalysis/synthesisReport.org

# Network plan sub-files
NETWORK_FILES = \
	06_networkPlanAndTopology/topologyDescription.org

# Security policies (all four)
POLICY_FILES = \
	07_generalSecurityPolicies/accessControlPolicy.org \
	07_generalSecurityPolicies/internetUsePolicy.org \
	07_generalSecurityPolicies/physicalAndITSecurityPolicy.org \
	07_generalSecurityPolicies/passwordAndEmailStandards.org

# Procedures (all four)
PROCEDURE_FILES = \
	08_proceduresAndGuidelines/onboardingOffboarding.org \
	08_proceduresAndGuidelines/assetDeletion.org \
	08_proceduresAndGuidelines/disasterRecoveryPlan.org \
	08_proceduresAndGuidelines/riskAwarenessTraining.org

# All Org source files
ORG_SOURCES = $(SECTION_FILES) $(RISK_FILES) $(NETWORK_FILES) $(POLICY_FILES) $(PROCEDURE_FILES)

# All assets (images, diagrams)
ASSETS = assets/*.png assets/*.jpg assets/*.drawio

# Complete list of dependencies for the main PDF
DEPENDENCIES = $(MAIN_SOURCE) $(ORG_SOURCES) $(ASSETS)

# ----------------------------------------------------------------------------
# Primary Targets
# ----------------------------------------------------------------------------

# Default target - build the PDF
all: directories $(PDF_DIR)/$(PROJECT_NAME).pdf
	@$(ECHO) "✓ Build complete: $(PDF_DIR)/$(PROJECT_NAME).pdf"

# Build the main PDF from Org-mode
$(PDF_DIR)/$(PROJECT_NAME).pdf: $(DEPENDENCIES)
	@$(ECHO) "📄 Building PDF from $(MAIN_SOURCE)..."
	@$(MKDIR) $(BUILD_DIR) $(PDF_DIR)
	@$(EMACS) $(MAIN_SOURCE) --batch -f org-latex-export-to-pdf --kill
	@mv $(MAIN_SOURCE:.org=.pdf) $(PDF_DIR)/$(PROJECT_NAME).pdf 2>/dev/null || true
	@$(ECHO) "✓ PDF generated at $(PDF_DIR)/$(PROJECT_NAME).pdf"

# Alternative build using Pandoc (if Emacs export fails)
pandoc: directories
	@$(ECHO) "📄 Building PDF with Pandoc..."
	@$(CAT) $(MAIN_SOURCE) | pandoc $(PANDOC_OPTS) -o $(PDF_DIR)/$(PROJECT_NAME).pdf
	@$(ECHO) "✓ PDF generated at $(PDF_DIR)/$(PROJECT_NAME).pdf"

# Quick draft build (skip heavy processing)
draft: directories
	@$(ECHO) "📄 Building draft PDF..."
	@$(EMACS) $(MAIN_SOURCE) --batch -f org-latex-export-to-pdf --kill 2>/dev/null || \
		($(ECHO) "⚠ Emacs export failed, trying Pandoc..." && $(MAKE) pandoc)
	@$(ECHO) "✓ Draft complete"

# ----------------------------------------------------------------------------
# Directory Management
# ----------------------------------------------------------------------------

directories:
	@$(MKDIR) $(BUILD_DIR) $(PDF_DIR) assets references

# ----------------------------------------------------------------------------
# Template Generation - Create missing files
# ----------------------------------------------------------------------------

# Generate all missing section files with templates
init: directories
	@$(ECHO) "🔧 Creating missing section files..."
	@for f in $(SECTION_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(ECHO) "Creating $$f"; \
			$(ECHO) "#+TITLE: $$(basename $$f .org | sed 's/^[0-9]*_//' | tr '_' ' ' | sed 's/.*/\u&/')" > $$f; \
			$(ECHO) "#+AUTHOR: Group X" >> $$f; \
			$(ECHO) "#+DATE: $$(date +'%Y-%m-%d')" >> $$f; \
			$(ECHO) "" >> $$f; \
			$(ECHO) "* TODO Write content for $$(basename $$f .org)" >> $$f; \
		fi \
	done
	@for f in $(RISK_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(MKDIR) $$(dirname $$f); \
			$(ECHO) "Creating $$f"; \
			$(ECHO) "#+TITLE: $$(basename $$f .org | sed 's/^[0-9]*_//' | tr '_' ' ')" > $$f; \
		fi \
	done
	@for f in $(NETWORK_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(MKDIR) $$(dirname $$f); \
			$(ECHO) "Creating $$f"; \
			$(ECHO) "#+TITLE: $$(basename $$f .org | sed 's/Policy//' | tr '_' ' ' | sed 's/.*/\u&/') Policy" > $$f; \
		fi \
	done
	@for f in $(POLICY_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(MKDIR) $$(dirname $$f); \
			$(ECHO) "Creating $$f"; \
			$(ECHO) "#+TITLE: $$(basename $$f .org | sed 's/Policy//' | tr '_' ' ' | sed 's/.*/\u&/') Policy" > $$f; \
		fi \
	done
	@for f in $(PROCEDURE_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(MKDIR) $$(dirname $$f); \
			$(ECHO) "Creating $$f"; \
			$(ECHO) "#+TITLE: $$(basename $$f .org | sed 's/^[0-9]*_//' | tr '_' ' ')" > $$f; \
		fi \
	done
	@if [ ! -f $(MAIN_SOURCE) ]; then \
		$(ECHO) "Creating $(MAIN_SOURCE) with INCLUDE directives..."; \
		$(MAKE) generate-main; \
	fi
	@$(ECHO) "✓ All template files created. Edit them with your content."

# Generate the main.org file with all includes
generate-main:
	@$(ECHO) "#+TITLE: IT Development Plan with Embedded Security" > $(MAIN_SOURCE)
	@$(ECHO) "#+AUTHOR: Group X | Members: [Your Names Here]" >> $(MAIN_SOURCE)
	@$(ECHO) "#+DATE: $$(date +'%Y-%m-%d')" >> $(MAIN_SOURCE)
	@$(ECHO) "#+OPTIONS: toc:t num:t" >> $(MAIN_SOURCE)
	@$(ECHO) "#+LATEX_CLASS: article" >> $(MAIN_SOURCE)
	@$(ECHO) "#+LATEX_CLASS_OPTIONS: [11pt]" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 1: Project Context and Purpose" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./01_projectContext.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 2: Scope and Executive Summary" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./02_scopeAndExecutiveSummary.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 3: Company Overview" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./03_companyOverview.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 4: Risk Assessment and Analysis" >> $(MAIN_SOURCE)
	@$(ECHO) "** Risk Log" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./04_riskAssessmentAndAnalysis/riskLog.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Risk Analysis" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./04_riskAssessmentAndAnalysis/riskAnalysis.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Short Synthesis Report" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./04_riskAssessmentAndAnalysis/synthesisReport.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 5: Departmental and Organizational Structure" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./05_departmentalStructure.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 6: Network Plan and Security Topology" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./06_networkPlanAndTopology/topologyDescription.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 7: General Security Policies" >> $(MAIN_SOURCE)
	@$(ECHO) "** Access Control" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./07_generalSecurityPolicies/accessControlPolicy.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Internet Use" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./07_generalSecurityPolicies/internetUsePolicy.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Physical and IT Security" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./07_generalSecurityPolicies/physicalAndITSecurityPolicy.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Password and Email Standards" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./07_generalSecurityPolicies/passwordAndEmailStandards.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 8: Procedures and Guidelines" >> $(MAIN_SOURCE)
	@$(ECHO) "** Onboarding and Offboarding" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./08_proceduresAndGuidelines/onboardingOffboarding.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Asset Deletion" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./08_proceduresAndGuidelines/assetDeletion.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Disaster Recovery Plan" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./08_proceduresAndGuidelines/disasterRecoveryPlan.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "** Risk Awareness Training" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./08_proceduresAndGuidelines/riskAwarenessTraining.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 9: Budget Plan" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./09_budgetPlan.org\"" >> $(MAIN_SOURCE)
	@$(ECHO) "" >> $(MAIN_SOURCE)
	@$(ECHO) "* Section 10: References and Appendix" >> $(MAIN_SOURCE)
	@$(ECHO) "#+INCLUDE: \"./10_referencesAndAppendix.org\"" >> $(MAIN_SOURCE)

# ----------------------------------------------------------------------------
# Utility Targets
# ----------------------------------------------------------------------------

# List all source files
list:
	@$(ECHO) "=== Project Source Files ==="
	@$(ECHO) ""
	@$(ECHO) "Main source: $(MAIN_SOURCE)"
	@$(ECHO) ""
	@$(ECHO) "Section files:"
	@for f in $(SECTION_FILES); do \
		if [ -f "$$f" ]; then $(ECHO) "  ✓ $$f"; else $(ECHO) "  ✗ $$f (missing)"; fi \
	done
	@$(ECHO) ""
	@$(ECHO) "Risk files:"
	@for f in $(RISK_FILES); do \
		if [ -f "$$f" ]; then $(ECHO) "  ✓ $$f"; else $(ECHO) "  ✗ $$f (missing)"; fi \
	done
	@$(ECHO) ""
	@$(ECHO) "Policy files:"
	@for f in $(POLICY_FILES); do \
		if [ -f "$$f" ]; then $(ECHO) "  ✓ $$f"; else $(ECHO) "  ✗ $$f (missing)"; fi \
	done
	@$(ECHO) ""
	@$(ECHO) "Procedure files:"
	@for f in $(PROCEDURE_FILES); do \
		if [ -f "$$f" ]; then $(ECHO) "  ✓ $$f"; else $(ECHO) "  ✗ $$f (missing)"; fi \
	done
	@$(ECHO) ""
	@$(ECHO) "Assets:"
	@ls assets/ 2>/dev/null || $(ECHO) "  (no assets found)"

# Check if all required files exist
check: list
	@$(ECHO) ""
	@$(ECHO) "=== Validation ==="
	@MISSING=0; \
	for f in $(SECTION_FILES) $(RISK_FILES) $(POLICY_FILES) $(PROCEDURE_FILES); do \
		if [ ! -f "$$f" ]; then \
			$(ECHO) "⚠ Missing: $$f"; \
			MISSING=1; \
		fi \
	done; \
	if [ $$MISSING -eq 0 ]; then \
		$(ECHO) "✓ All required files present"; \
	else \
		$(ECHO) "✗ Some files missing. Run 'make init' to create templates."; \
	fi

# Clean build artifacts
clean:
	@$(ECHO) "🧹 Cleaning build artifacts..."
	@$(RM) $(BUILD_DIR) $(PDF_DIR)
	@$(RM) *.aux *.log *.out *.toc *.tex
	@$(ECHO) "✓ Clean complete"

# Deep clean (removes generated PDFs and build dirs)
distclean: clean
	@$(ECHO) "🧹 Deep cleaning..."
	@$(RM) $(MAIN_SOURCE:.org=.pdf)
	@$(ECHO) "✓ Deep clean complete"

# Watch for changes and auto-rebuild (requires entr)
watch:
	@$(ECHO) "👀 Watching for changes. Press Ctrl+C to stop."
	@$(FIND) . -name "*.org" -o -name "*.png" -o -name "*.drawio" | entr -r $(MAKE) all

# Count words in all source files
wordcount:
	@$(ECHO) "=== Word Count ==="
	@$(CAT) $(ORG_SOURCES) 2>/dev/null | pandoc -t plain | wc -w
	@$(ECHO) "words (excluding front matter)"

# Show status of all deliverables
status:
	@$(ECHO) "=== Deliverable Status ==="
	@$(ECHO) ""
	@$(ECHO) "Section 1: Project Context" | awk '{printf "%-40s", $$0}'; \
		[ -f "01_projectContext.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 2: Scope & Executive Summary" | awk '{printf "%-40s", $$0}'; \
		[ -f "02_scopeAndExecutiveSummary.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 3: Company Overview" | awk '{printf "%-40s", $$0}'; \
		[ -f "03_companyOverview.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 4: Risk Assessment" | awk '{printf "%-40s", $$0}'; \
		[ -f "04_riskAssessmentAndAnalysis/riskLog.org" ] && \
		[ -f "04_riskAssessmentAndAnalysis/riskAnalysis.org" ] && \
		[ -f "04_riskAssessmentAndAnalysis/synthesisReport.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 5: Departmental Structure" | awk '{printf "%-40s", $$0}'; \
		[ -f "05_departmentalStructure.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 6: Network Plan" | awk '{printf "%-40s", $$0}'; \
		[ -f "06_networkPlanAndTopology/topologyDescription.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 7: Security Policies (4)" | awk '{printf "%-40s", $$0}'; \
		[ -f "07_generalSecurityPolicies/accessControlPolicy.org" ] && \
		[ -f "07_generalSecurityPolicies/internetUsePolicy.org" ] && \
		[ -f "07_generalSecurityPolicies/physicalAndITSecurityPolicy.org" ] && \
		[ -f "07_generalSecurityPolicies/passwordAndEmailStandards.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 8: Procedures (4)" | awk '{printf "%-40s", $$0}'; \
		[ -f "08_proceduresAndGuidelines/onboardingOffboarding.org" ] && \
		[ -f "08_proceduresAndGuidelines/assetDeletion.org" ] && \
		[ -f "08_proceduresAndGuidelines/disasterRecoveryPlan.org" ] && \
		[ -f "08_proceduresAndGuidelines/riskAwarenessTraining.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 9: Budget Plan" | awk '{printf "%-40s", $$0}'; \
		[ -f "09_budgetPlan.org" ] && $(ECHO) "✅" || $(ECHO) "❌"
	@$(ECHO) "Section 10: References" | awk '{printf "%-40s", $$0}'; \
		[ -f "10_referencesAndAppendix.org" ] && $(ECHO) "✅" || $(ECHO) "❌"

# ----------------------------------------------------------------------------
# Archive and Submission
# ----------------------------------------------------------------------------

# Create a submission archive (zip file)
archive: all
	@$(ECHO) "📦 Creating submission archive..."
	@zip -r $(PROJECT_NAME).zip $(PDF_DIR)/$(PROJECT_NAME).pdf \
		$(ORG_SOURCES) $(MAIN_SOURCE) assets/ references/ -x "*.DS_Store"
	@$(ECHO) "✓ Archive created: $(PROJECT_NAME).zip"

# Submit to Google Classroom (opens browser)
submit:
	@$(ECHO) "🌐 Opening Google Classroom..."
	@open "https://classroom.google.com" 2>/dev/null || \
	 xdg-open "https://classroom.google.com" 2>/dev/null || \
	 $(ECHO) "Please manually go to Google Classroom to submit"

# ----------------------------------------------------------------------------
# Help
# ----------------------------------------------------------------------------

help:
	@$(ECHO) "Available targets:"
	@$(ECHO) ""
	@$(ECHO) "  make all          - Build the complete final PDF"
	@$(ECHO) "  make draft        - Quick build (faster, less formatting)"
	@$(ECHO) "  make pandoc       - Build PDF using Pandoc (fallback method)"
	@$(ECHO) "  make init         - Create all missing section files with templates"
	@$(ECHO) "  make list         - Show all source files (✓ = exists, ✗ = missing)"
	@$(ECHO) "  make check        - Validate all required files exist"
	@$(ECHO) "  make status       - Show which deliverables are complete"
	@$(ECHO) "  make wordcount    - Count words in all source files"
	@$(ECHO) "  make watch        - Auto-rebuild when files change (needs entr)"
	@$(ECHO) "  make clean        - Remove build directories"
	@$(ECHO) "  make distclean    - Deep clean (removes generated PDFs)"
	@$(ECHO) "  make archive      - Create ZIP file for submission"
	@$(ECHO) "  make submit       - Open Google Classroom in browser"
	@$(ECHO) "  make help         - Show this help message"
	@$(ECHO) ""
	@$(ECHO) "Quick start:"
	@$(ECHO) "  1. make init      - Creates all template files"
	@$(ECHO) "  2. Edit *.org files with your content"
	@$(ECHO) "  3. make all       - Generate the PDF"
	@$(ECHO) "  4. make archive   - Package for submission"

# ----------------------------------------------------------------------------
# Phony targets (not actual files)
# ----------------------------------------------------------------------------

.PHONY: all directories pandoc draft init generate-main list check clean distclean watch wordcount status archive submit help
