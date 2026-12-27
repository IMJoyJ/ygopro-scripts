--サブテラーマリス・グライオース
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：自己场上的表侧表示怪兽变成里侧表示时，自己场上没有表侧表示怪兽存在的场合才能发动。这张卡从手卡守备表示特殊召唤。
-- ②：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
-- ③：这张卡反转的场合才能发动。从卡组选1张卡送去墓地。
function c1151281.initial_effect(c)
	-- ③：这张卡反转的场合才能发动。从卡组选1张卡送去墓地。（这个卡名的③的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1151281,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,1151281)
	e1:SetTarget(c1151281.target)
	e1:SetOperation(c1151281.operation)
	c:RegisterEffect(e1)
	-- ①：自己场上的表侧表示怪兽变成里侧表示时，自己场上没有表侧表示怪兽存在的场合才能发动。这张卡从手卡守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1151281,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_HAND)
	e2:SetCode(EVENT_CHANGE_POS)
	e2:SetCondition(c1151281.spcon)
	e2:SetTarget(c1151281.sptg)
	e2:SetOperation(c1151281.spop)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(1151281,2))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c1151281.postg)
	e3:SetOperation(c1151281.posop)
	c:RegisterEffect(e3)
end
-- ③效果的发动检查与信息设置：确认卡组存在可送去墓地的卡，并登记送墓操作信息。
function c1151281.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己卡组中是否存在至少1张可以送去墓地的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的送去墓地操作信息（从 tp 卡组送1张卡去墓地）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理：让玩家从自己卡组选择1张可送去墓地的卡并送去墓地。
function c1151281.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家 tp 发出“请选择要送去墓地的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家 tp 从自己卡组选择1张可以送去墓地的卡。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因送去墓地。
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- 触发过滤条件：控制者为 tp、状态变化前为表侧表示、当前变为里侧表示的卡。
function c1151281.cfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsFacedown() and c:IsControler(tp)
end
-- ①效果的发动条件：事件卡组 eg 中存在自己场上由表侧变成里侧的怪兽，且自己怪兽区当前没有表侧表示怪兽。
function c1151281.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c1151281.cfilter,1,nil,tp)
		-- 检查自己怪兽区（LOCATION_MZONE）中不存在任何表侧表示的怪兽。
		and not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的发动检查与信息设置：确认自己怪兽区有空位、无表侧怪兽且自身可守备表示特殊召唤（注意第57行省略了 POS_FACEUP_DEFENSE 参数）。
function c1151281.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己怪兽区至少有1个可用的空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 再次确认自己怪兽区中不存在任何表侧表示的怪兽。
		and not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
		-- 【脚本缺陷/YGO311】spop 中仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤自身，但此处 IsCanBeSpecialSummoned 省略了第6参数 sumpos（默认 POS_FACEUP）。虽本卡不是连接怪兽，但在存在“不能守备表示特殊召唤”等表示形式封锁效果时可能发生误判；规范写法应显式传入 POS_FACEUP_DEFENSE。
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的特殊召唤操作信息，对象为这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理：若这张卡仍与本效果相关联，则从手卡以表侧守备表示特殊召唤到自己场上。
function c1151281.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧守备表示特殊召唤到玩家 tp 的场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的发动检查与信息设置：确认自身可以变成里侧表示且本回合表侧期间未使用过此效果，随后登记表示形式变更信息。
function c1151281.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(1151281)==0 end
	c:RegisterFlagEffect(1151281,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 设置当前连锁的改变表示形式操作信息，对象为这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- ②效果的处理：若这张卡仍与本效果相关联且为表侧表示，则将其变为里侧守备表示。
function c1151281.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 将这张卡的表示形式变更为里侧守备表示。
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
