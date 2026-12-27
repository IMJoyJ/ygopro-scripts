--フィッシュボーグ－プランター
-- 效果：
-- 只在这张卡在墓地存在才能发动1次。自己卡组最上面的卡送去墓地。送去墓地的卡是水属性怪兽的场合，再把这张卡从墓地特殊召唤。「电子鱼人-栽培者」的效果1回合只能使用1次。
function c51282878.initial_effect(c)
	-- 只在这张卡在墓地存在才能发动1次。自己卡组最上面的卡送去墓地。送去墓地的卡是水属性怪兽的场合，再把这张卡从墓地特殊召唤。「电子鱼人-栽培者」的效果1回合只能使用1次。【脚本缺陷 YGO316】e1:SetCategory 仅声明了 CATEGORY_SPECIAL_SUMMON，遗漏了 CATEGORY_DECKDES。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51282878,0))  --"卡组送墓"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_NO_TURN_RESET)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,51282878)
	e1:SetTarget(c51282878.target)
	e1:SetOperation(c51282878.operation)
	c:RegisterEffect(e1)
end
-- 发动条件检查：确认己方可以将卡组顶端1张卡送去墓地、自己怪兽区有空位且墓地的这张卡可以被特殊召唤。
function c51282878.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方玩家是否可以把卡组最上面的1张卡送去墓地。
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 检查自己怪兽区是否至少有1个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向引擎登记本效果包含将自己卡组顶1张卡送去墓地的操作信息。【脚本缺陷 YGO316】此处声明了 CATEGORY_DECKDES 且 operation 确定执行 Duel.DiscardDeck，但效果 e1 的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏标 CATEGORY_DECKDES。实际影响：依赖 SetCategory 判定的卡片效果或 AI 无法识别该效果包含卡组送墓处理。正确思路：改为 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES)。
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
	-- 向引擎登记本效果包含将这张卡自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义效果处理：若卡组有卡则将卡组顶1张卡送墓；若该卡确实送到了墓地且是水属性怪兽，同时自身仍与效果保持联系，则在中断时点后将自身特殊召唤。
function c51282878.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 确认自己卡组至少有1张卡，否则直接终止处理。
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	-- 以效果原因将自己卡组最上面的1张卡送去墓地。
	Duel.DiscardDeck(tp,1,REASON_EFFECT)
	local c=e:GetHandler()
	-- 获取刚才从卡组送去墓地的那张卡。
	local tc=Duel.GetOperatedGroup():GetFirst()
	if tc and c:IsRelateToEffect(e) and tc:IsLocation(LOCATION_GRAVE) and tc:IsAttribute(ATTRIBUTE_WATER) then
		-- 中断当前效果处理，使后续特殊召唤视为与卡组送墓不同时发生（按卡文「那之后/再」处理，可导致错时点）。
		Duel.BreakEffect()
		-- 将墓地的这张卡表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
