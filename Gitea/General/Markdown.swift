//
//  Markdown.swift
//  Gitea
//
//  Created by Felix Schindler on 18.11.26.
//

import MarkdownView
import SwiftUI
import Textual
import UIKit

enum MarkdownStyle: String {
	case raw,
		rendered,
		html
}

/// Renders markdown the way it is configured in Settings.
struct Markdown: View {
	@Environment(\.colorScheme) private var colorScheme
	@AppStorage("markdownStyle") private var style = MarkdownStyle.rendered

	private let content: String

	init(_ content: String) {
		self.content = content.emojized()
	}

	var body: some View {
		switch style {
		case .raw:
			CodeTextView(content, language: "markdown", colorScheme: colorScheme)
		case .rendered:
			structured
		case .html:
			if content.contains("<"), !hasRelativeImage {
				HTMLMarkdown(content)
			} else {
				structured
			}
		}
	}

	private var structured: some View {
		StructuredText(markdown: content)
			.textual.structuredTextStyle(.gitHub)
			.textual.textSelection(.enabled)
	}

	/// The web view has no base URL, so images with relative paths would stay broken.
	private var hasRelativeImage: Bool {
		content.range(of: #"!\[[^\]]*\]\((?!https?://)"#, options: .regularExpression) != nil
	}
}

private struct HTMLMarkdown: View {
	private let content: String

	@State
	private var height: CGFloat = 1

	init(_ content: String) {
		self.content = content
	}

	private static let compactCSS =
		"body{margin:0 !important;padding:0 !important;}"
		+ ".container{padding-left:0 !important;padding-right:0 !important;}"
		+ "#contents>:first-child{margin-top:0 !important;}"
		+ "#contents>:last-child{margin-bottom:0 !important;}"

	var body: some View {
		MarkdownUI(body: content, css: Self.compactCSS, styled: true)
			.onTouchLink { request in
				if let url = request.url {
					UIApplication.shared.open(url)
				}
				return false
			}
			.onRendered { renderedHeight in
				if renderedHeight > 0, abs(renderedHeight - height) > 1 {
					height = renderedHeight
				}
			}
			.frame(maxWidth: .infinity)
			.frame(height: height)
	}
}
