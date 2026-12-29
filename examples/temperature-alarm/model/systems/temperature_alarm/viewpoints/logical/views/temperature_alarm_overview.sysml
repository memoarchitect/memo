package memo_examples_temperature_alarm_viewpoints_logical_views_temperature_alarm_overview {
    private import memo::*;
    private import memo_examples_temperature_alarm::*;

    view temperatureAlarmOverview : MemoBlockDefinitionView {
        expose memo_examples_temperature_alarm::*;
        attribute depth = 2;
        ref :>> subjectElement = temperatureAlarm; ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
