# Rubylode Agenda: dated meeting agendas with progress change and closed tickets for Redmine
# Copyright (C) 2026  Nick Gorbikoff
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software

module RubylodeAgenda
  # What the sidebar shows for one agenda. An open agenda is computed live; a closed one reads its counts and its
  # progress from the snapshot taken when it closed (or live, for an agenda closed before snapshots existed). The
  # closed-ticket list and the closed-per-person table are always live queries under the viewer's own visibility. "Before" is the previous agenda's
  # snapshot, when there is one.
  class SincePreviousAgenda
    CLOSED_LIST_LIMIT = 10

    StageRow = Struct.new(:name, :before, :after, keyword_init: true)

    attr_reader :agenda, :project

    def initialize(project:, viewer:, agenda:)
      @project = project
      @viewer = viewer
      @agenda = agenda
    end

    def from_snapshot?
      !agenda.open? && !snapshot.nil?
    end

    def snapshot
      agenda.snapshot
    end

    def as_of
      snapshot.taken_at.to_date if from_snapshot?
    end

    def previous_snapshot
      return @previous_snapshot if defined?(@previous_snapshot)

      @previous_snapshot = agenda.previous&.snapshot
    end

    def progress_after
      value = from_snapshot? ? snapshot.percent : reading.percent
      value&.round
    end

    def progress_before
      previous_snapshot&.percent&.round
    end

    def progress_available?
      !progress_after.nil?
    end

    # Points gained since the previous agenda, nil when either end is missing.
    def progress_change
      progress_after - progress_before if progress_after && progress_before
    end

    # The stages that moved since the previous meeting, last stage first. Against no previous meeting there is no
    # movement to show, so the stages still open are listed instead. The others are only counted.
    def stage_rows
      @stage_rows ||= all_stage_rows.select { |row| worth_listing?(row) }.reverse
    end

    def unchanged_stage_count
      all_stage_rows.size - stage_rows.size
    end

    def numbers
      @numbers ||= from_snapshot? ? snapshot.numbers : live_numbers
    end

    # Where the closed tickets came from: per project, or per category.
    def closed_breakdown
      @closed_breakdown ||= ClosedBreakdown.new(project: @project, viewer: @viewer, agenda: agenda)
    end

    # Closed per person ranks people, so a project shows it only when it chose to; otherwise it is not even counted.
    def show_closed_per_person?
      ProjectSetting.where(project_id: @project.id).pick(:show_closed_per_person) == true
    end

    # Where each number leads in Redmine's own issue list.
    def list_links
      @list_links ||= IssueListLinks.new(project: @project, viewer: @viewer, agenda: agenda)
    end

    # The course of the numbers over the recent agendas, ending with the ones shown here.
    def history
      @history ||= NumberHistory.new(agenda: agenda, current_numbers: numbers)
    end

    # The previous agenda's stored numbers; empty when it has no snapshot.
    def previous_numbers
      previous_snapshot&.numbers || {}
    end

    # Always live under the viewer's own visibility, for an open agenda and a closed one alike.
    def closed_per_person
      @closed_per_person ||= Numbers.new(project: @project, viewer: @viewer, agenda: agenda).closed_per_person
    end

    def closed_issues
      @closed_issues ||= ClosedIssues.new(project: @project, viewer: @viewer, agenda: agenda)
    end

    private

    def all_stage_rows
      @all_stage_rows ||= begin
        before_by_version = (previous_snapshot&.stages || []).index_by { |stage| stage["version_id"] }
        names = visible_version_names(after_stages.map { |stage| stage["version_id"] })
        after_stages.map do |stage|
          StageRow.new(name: names.fetch(stage["version_id"]) { I18n.t("rubylode_agenda.sidebar.another_stage") }, before: before_by_version[stage["version_id"]], after: stage)
        end
      end
    end

    def worth_listing?(row)
      return row.after["done"] < row.after["total"] if previous_snapshot.nil?

      row.before.nil? || row.before["done"] != row.after["done"] || row.before["total"] != row.after["total"]
    end

    def visible_version_names(version_ids)
      Version.visible(@viewer).where(id: version_ids).pluck(:id, :name).to_h
    end

    def reading
      @reading ||= ProgressReading.new(project: @project, viewer: @viewer, agenda: agenda)
    end

    def after_stages
      (from_snapshot? ? snapshot.stages : reading.stages) || []
    end

    def live_numbers
      Numbers.new(project: @project, viewer: @viewer, agenda: agenda).to_h
    end
  end
end
