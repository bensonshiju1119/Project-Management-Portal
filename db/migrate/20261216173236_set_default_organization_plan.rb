class SetDefaultOrganizationPlan < ActiveRecord::Migration[7.0]
  def up
    change_column_default :organizations, :plan, "free"
    execute "UPDATE organizations SET plan = 'free' WHERE plan IS NULL OR plan = ''"
  end

  def down
    change_column_default :organizations, :plan, nil
  end
end