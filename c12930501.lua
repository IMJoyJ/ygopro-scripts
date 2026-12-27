--暗黒の魔再生
-- 效果：
-- ①：对方怪兽的攻击宣言时，以对方墓地1张魔法卡为对象才能发动。那张卡在自己场上盖放。
-- ②：把墓地的这张卡除外，从手卡以及自己场上盖放的卡之中把1张「死者苏生」送去墓地才能发动。从自己墓地选1只「太阳神之翼神龙」无视召唤条件特殊召唤。那之后，可以选对方场上1只怪兽送去墓地。这个效果特殊召唤的怪兽在结束阶段送去墓地。
function c12930501.initial_effect(c)
	-- 记录这张卡的文本中记载了「拉之翼神龙」（10000010）
	aux.AddCodeList(c,10000010)
	-- ①：对方怪兽的攻击宣言时，以对方墓地1张魔法卡为对象才能发动。那张卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12930501,0))
	e1:SetCategory(CATEGORY_LEAVE_GRAVE+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c12930501.condition)
	e1:SetTarget(c12930501.target)
	e1:SetOperation(c12930501.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，从手卡以及自己场上盖放的卡之中把1张「死者苏生」送去墓地才能发动。从自己墓地选1只「拉之翼神龙」无视召唤条件特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12930501,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCost(c12930501.spcost)
	e2:SetTarget(c12930501.sptg)
	e2:SetOperation(c12930501.spop)
	c:RegisterEffect(e2)
end
-- 检查效果①的发动条件
function c12930501.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家不是自己（即对方怪兽的攻击宣言时）
	return tp~=Duel.GetTurnPlayer()
end
-- 筛选魔法卡且可无视区域限制检查是否能盖放，若是场地魔法或魔陷区有空位则通过
function c12930501.filter(c,ft)
	return c:IsType(TYPE_SPELL) and c:IsSSetable(true) and (c:IsType(TYPE_FIELD) or ft>0)
end
-- 检查并选择效果①的取对象目标（对方墓地1张魔法卡）
function c12930501.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己魔法与陷阱区域的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then ft=ft-1 end
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c12930501.filter(chkc,ft) end
	-- 检查对方墓地是否存在可盖放的魔法卡
	if chk==0 then return Duel.IsExistingTarget(c12930501.filter,tp,0,LOCATION_GRAVE,1,nil,ft) end
	-- 提示玩家选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家选择对方墓地1张可盖放的魔法卡作为对象
	local g=Duel.SelectTarget(tp,c12930501.filter,tp,0,LOCATION_GRAVE,1,1,nil,ft)
	-- 设置操作信息：涉及离开墓地的卡片
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,#g,0,0)
end
-- 效果①处理：将对象魔法卡盖放到自己场上
function c12930501.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象魔法卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 在自己场上盖放该魔法卡
		Duel.SSet(tp,tc,tp)
	end
end
-- 筛选可作为代价送去墓地的手卡或自己场上里侧表示的「死者苏生」（83764718）
function c12930501.spcfilter(c)
	return c:IsCode(83764718) and c:IsAbleToGraveAsCost()
		and (c:IsFacedown() or c:IsLocation(LOCATION_HAND))
end
-- 检查并支付效果②的发动代价
function c12930501.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost()
		-- 检查手卡及自己场上是否存在可送去墓地的盖放或手卡状态的「死者苏生」
		and Duel.IsExistingMatchingCard(c12930501.spcfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,nil) end
	-- 将墓地的这张卡表侧除外作为代价
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从手卡或自己场上盖放的卡中选择1张「死者苏生」
	local g=Duel.SelectMatchingCard(tp,c12930501.spcfilter,tp,LOCATION_ONFIELD+LOCATION_HAND,0,1,1,nil)
	-- 将所选「死者苏生」送去墓地作为代价
	Duel.SendtoGrave(g,REASON_COST)
end
-- 筛选自己墓地中可无视召唤条件特殊召唤的「拉之翼神龙」（10000010）
function c12930501.sptgfilter(c,e,tp)
	return c:IsCode(10000010) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 检查效果②的发动条件并登记操作信息
function c12930501.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在可特殊召唤的「拉之翼神龙」
	if chk==0 then return Duel.IsExistingMatchingCard(c12930501.sptgfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 确认自己主要怪兽区域至少有1个空位
		and Duel.GetMZoneCount(tp)>0 end
	-- 设置操作信息：从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 筛选可被效果送去墓地的怪兽
function c12930501.tgfilter(c)
	return c:IsAbleToGrave()
end
-- 效果②处理：从自己墓地选1只「拉之翼神龙」无视召唤条件特殊召唤，并登记结束阶段送墓效果与处理可选追加送墓
function c12930501.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区域没有空位则终止处理
	if Duel.GetMZoneCount(tp)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只「拉之翼神龙」
	local tc=Duel.SelectMatchingCard(tp,c12930501.sptgfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
	-- 若成功无视召唤条件表侧表示特殊召唤该「拉之翼神龙」，则继续后续处理
	if tc and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)>0 then
		local fid=e:GetHandler():GetFieldID()
		tc:RegisterFlagEffect(12930501,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 那之后，可以选对方场上1只怪兽送去墓地。这个效果特殊召唤的怪兽在结束阶段送去墓地。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabel(fid)
		e1:SetLabelObject(tc)
		e1:SetCondition(c12930501.tgcon)
		e1:SetOperation(c12930501.tgop)
		-- 为自己注册在结束阶段将特招的「拉之翼神龙」送去墓地的全局连续效果
		Duel.RegisterEffect(e1,tp)
		-- 检查对方场上是否存在可送去墓地的怪兽
		if Duel.IsExistingMatchingCard(c12930501.tgfilter,tp,0,LOCATION_MZONE,1,nil)
			-- 询问玩家是否选对方场上1只怪兽送去墓地
			and Duel.SelectYesNo(tp,aux.Stringid(12930501,2)) then  --"是否选对方怪兽送去墓地？"
			-- 中断当前效果处理，使追加送墓与特殊召唤不同时发生
			Duel.BreakEffect()
			-- 提示玩家选择要送去墓地的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			-- 让玩家选择对方场上1只可送去墓地的怪兽
			local g=Duel.SelectMatchingCard(tp,c12930501.tgfilter,tp,0,LOCATION_MZONE,1,1,nil)
			-- 手动提示对方所选择的怪兽
			Duel.HintSelection(g)
			-- [YGO402 规范遗漏/缺陷] 将所选对方怪兽送去墓地；但 e2:SetCategory(CATEGORY_SPECIAL_SUMMON) 未包含 CATEGORY_TOGRAVE（尽管是「那之后，可以……」的可选追加处理，仍属同一效果发动内可执行的送墓操作，漏标可能导致依赖效果分类检查的 AI/效果判定遗漏）
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
	end
end
-- 结束阶段送墓效果的条件：检查目标怪兽是否仍持有本次特殊召唤的匹配标识，否则重置效果
function c12930501.tgcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(12930501)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段送墓效果的处理：将记录的「拉之翼神龙」送去墓地
function c12930501.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 将该「拉之翼神龙」以效果原因送去墓地
	Duel.SendtoGrave(e:GetLabelObject(),REASON_EFFECT)
end
