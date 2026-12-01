//
//  FileExtensions.swift
//  Gitea
//
//  Created by Felix Schindler on 18.11.26.
//

import Foundation
import UniformTypeIdentifiers

enum Formats {
	static func isAudio(_ fileExtension: String) -> Bool {
		utType(of: fileExtension)?.conforms(to: .audio) == true
	}

	static func isVideo(_ fileExtension: String) -> Bool {
		// Matroska has no built-in type on iOS, so UTType would not match it.
		fileExtension == "mkv" || utType(of: fileExtension)?.conforms(to: .movie) == true
	}

	static func isImage(_ fileExtension: String) -> Bool {
		// UIImage can't decode SVG, so it has to stay plain text.
		fileExtension != "svg" && utType(of: fileExtension)?.conforms(to: .image) == true
	}

	static func isPDF(_ fileExtension: String) -> Bool {
		utType(of: fileExtension)?.conforms(to: .pdf) == true
	}

	static func isBinary(_ fileExtension: String) -> Bool {
		binaryFormats.contains(fileExtension)
	}

	private static func utType(of fileExtension: String) -> UTType? {
		UTType(filenameExtension: fileExtension)
	}

	private static let binaryFormats = [
		"bin", "lockb", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "exe", "app", "msi", "apk",
		"jar", "zip", "tar", "gz", "7z", "rar", "iso", "dmg", "pkg", "deb", "rpm", "xz",
	]
}
