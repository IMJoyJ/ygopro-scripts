--転生炎獣Bバイソン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己墓地有「转生炎兽」怪兽3只以上存在的场合才能发动。这张卡从手卡守备表示特殊召唤。
-- ②：以最多有对方场上的表侧表示的卡数量的自己墓地的炎属性连接怪兽为对象才能发动。那些怪兽回到额外卡组。那之后，可以选最多有回去的卡数量的对方场上的表侧表示的卡，直到回合结束时那个效果无效。
function c25166510.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己墓地有「转生炎兽」怪兽3只以上存在的场合才能发动。这张卡从手卡守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25166510,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,25166510)
	e1:SetCondition(c25166510.spcon)
	e1:SetTarget(c25166510.sptg)
	e1:SetOperation(c25166510.spop)
	c:RegisterEffect(e1)
	-- ②：以最多有对方场上的表侧表示的卡数量的自己墓地的炎属性连接怪兽为对象才能发动。那些怪兽回到额外卡组。那之后，可以选最多有回去的卡数量的对方场上的表侧表示的卡，直到回合结束时那个效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(25166510,1))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,25166511)
	e2:SetTarget(c25166510.target)
	e2:SetOperation(c25166510.operation)
	c:RegisterEffect(e2)
end
-- 过滤条件：判断卡片是否为「转生炎兽」怪兽
function c25166510.cfilter(c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_MONSTER)
end
-- ①效果发动条件：判断自己墓地是否存在至少3只「转生炎兽」怪兽
function c25166510.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地是否有至少3只满足 s.cfilter 的「转生炎兽」怪兽
	return Duel.IsExistingMatchingCard(c25166510.cfilter,tp,LOCATION_GRAVE,0,3,nil)
end
-- ①效果发动检测与操作信息设置：确认自己怪兽区有空位且这张卡能守备表示特殊召唤
function c25166510.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要/额外怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end
	-- 设置当前连锁的操作信息为特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若这张卡仍与效果有联系，则从手卡表侧守备表示特殊召唤
function c25166510.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- 返回额外过滤条件：判断卡片是否为能返回额外卡组的炎属性连接怪兽
function c25166510.tdfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_LINK) and c:IsAbleToExtra()
end
-- ②效果取对象与操作信息设置：统计对方场上表侧表示卡数量作为上限，选择自己墓地炎属性连接怪兽为对象
function c25166510.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c25166510.tdfilter(chkc) end
	-- 统计对方场上表侧表示卡片的数量
	local ct=Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	-- 发动条件检测：对方场上有至少1张表侧表示的卡，且自己墓地有至少1只可作为对象的炎属性连接怪兽
	if chk==0 then return ct>0 and Duel.IsExistingTarget(c25166510.tdfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择要返回卡组的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择1至ct只炎属性连接怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c25166510.tdfilter,tp,LOCATION_GRAVE,0,1,ct,nil)
	-- 设置当前连锁的操作信息为将所选对象返回卡组（注：此处传入 CATEGORY_TODECK 而非 SetCategory 中的 CATEGORY_TOEXTRA）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
end
-- ②效果处理：将对象怪兽返回额外卡组，若成功返回则可另选最多有返回数量的对方场上表侧表示卡，使其效果直到回合结束时无效
function c25166510.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象中筛选出仍与本效果有联系的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 将符合条件的炎属性连接怪兽以效果原因返回额外卡组，并记录实际返回数量
	local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 获取对方场上所有可被无效化效果的表侧表示卡片
	local tg=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	-- 若有怪兽成功返回、对方存在可无效的卡，则询问玩家是否选择卡片无效其效果
	if ct>0 and #tg>0 and Duel.SelectYesNo(tp,aux.Stringid(25166510,2)) then  --"是否选卡无效？"
		-- 中断当前效果处理（使返回额外卡组与效果无效视为不同时处理）
		Duel.BreakEffect()
		-- 向自己发送选择要无效的卡片的提示消息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		local sg=tg:Select(tp,1,ct,nil)
		-- 高亮显示被选中要无效的对方卡片
		Duel.HintSelection(sg)
		local tc=sg:GetFirst()
		while tc do
			-- 为选中的对方卡片施加单卡效果无效（EFFECT_DISABLE），持续至回合结束或标准重置事件
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- 为选中的对方卡片施加发动效果无效（EFFECT_DISABLE_EFFECT），持续至回合结束或标准重置事件。【缺陷提示：第74行缺少 e2:SetValue(RESET_TURN_SET)】
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 将单卡效果设为 EFFECT_DISABLE_EFFECT（使卡片发动的效果被无效）。【静态诊断 YGO307 核实为真实脚本缺陷：缺少 e2:SetValue(RESET_TURN_SET)。据 ocgcore processor.cpp(2067,4115) 源码，派生 EFFECT_DISABLE_CHAIN 时会使用 RESET_EVENT | deffect->get_value()，缺失 SetValue(RESET_TURN_SET) 将导致目标怪兽在发动效果时变为里侧表示（如被月之书盖放）后，该连锁的无效化标志可能无法正确重置】
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			tc=sg:GetNext()
		end
	end
end
