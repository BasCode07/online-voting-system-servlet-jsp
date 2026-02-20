package com.bascode.model.enums;

public enum Position {
    PRESIDENT("President"),
    VICE_PRESIDENT("Vice President"),
    SECRETARY("Secretary"),
    TREASURER("Treasurer");
    
    private final String displayName;

    Position(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }
}
