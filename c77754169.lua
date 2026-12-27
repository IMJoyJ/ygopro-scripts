--超装甲兵器ロボ ブラックアイアンG
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己墓地有昆虫族同名怪兽3只存在的场合，以那之内的任意数量为对象才能发动。这张卡从手卡特殊召唤。那之后，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：把这张卡的效果装备的1张怪兽卡送去墓地才能发动。持有送去墓地的那张卡的攻击力以上的攻击力的对方场上的怪兽全部破坏。
function c77754169.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己墓地有昆虫族同名怪兽3只存在的场合，以那之内的任意数量为对象才能发动。这张卡从手卡特殊召唤。那之后，作为对象的怪兽当作装备卡使用给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77754169,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,77754169)
	e1:SetTarget(c77754169.sptg)
	e1:SetOperation(c77754169.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把这张卡的效果装备的1张怪兽卡送去墓地才能发动。持有送去墓地的那张卡的攻击力以上的攻击力的对方场上的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(77754169,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,77754170)
	e2:SetCost(c77754169.descost)
	e2:SetTarget(c77754169.destg)
	e2:SetOperation(c77754169.desop)
	c:RegisterEffect(e2)
end
-- 效果①的对象过滤函数：筛选墓地中可成为对象、满足场上唯一性且存在至少2只同名卡的昆虫族怪兽
function c77754169.eqfilter(c,e,tp)
	return c:IsRace(RACE_INSECT) and c:IsCanBeEffectTarget(e) and c:CheckUniqueOnField(tp)
		-- 检查自己墓地中除自身外是否还存在至少2只与c同名的卡（合计至少3只同名怪兽）
		and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,2,c,c:GetCode())
end
-- 子组选择校验函数：确保所选全部对象怪兽的卡名相同（去重后种类数为1）
function c77754169.fselect(g)
	return g:GetClassCount(Card.GetCode)==1
end
-- 效果①的发动检测函数：检查自己怪兽区有空位、自身可特召，且墓地存在满足1到魔陷区空位数（上限3）张的同名昆虫族怪兽子组
function c77754169.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己墓地中全部满足c77754169.eqfilter条件的候选怪兽组
	local g=Duel.GetMatchingGroup(c77754169.eqfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 计算本次最多可选取的对象数：取自己魔陷区可用空位数与3的较小值
	local ft=math.min((Duel.GetLocationCount(tp,LOCATION_SZONE)),3)
	-- 发动检测条件开始：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and g:CheckSubGroup(c77754169.fselect,1,ft)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向玩家发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	local sg=g:SelectSubGroup(tp,c77754169.fselect,false,1,ft)
	-- 将选中的同名昆虫族怪兽组sg设为当前连锁的对象
	Duel.SetTargetCard(sg)
	-- 登记效果信息：涉及把sg中的怪兽离开墓地
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,sg:GetCount(),0,0)
	-- 登记效果信息：涉及特殊召唤手卡中的本卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：先从手卡特殊召唤本卡，成功后断开同时处理并将仍有关联的对象怪兽当作装备卡逐一装备给本卡
function c77754169.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认本卡仍与本效果有关联，并将其从手卡以表侧表示特殊召唤到自己场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取特殊召唤后自己魔陷区当前的可用空位数
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		-- 获取发动时的目标卡片组，并过滤保留仍与本效果保持关联的卡
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
		if ft<g:GetCount() then return end
		-- 插入BreakEffect，使「特殊召唤」与「当作装备卡装备」视为不同时处理
		Duel.BreakEffect()
		-- 遍历目标卡片组中的每张怪兽tc，逐一执行装备处理
		for tc in aux.Next(g) do
			-- [真实脚本缺陷/YGO382] 场外卡经Duel.Equip作为装备卡置入魔陷区前未校验not tc:IsForbidden()（前序eqfilter也未检查IsForbidden），ocgcore operations.cpp的field::equip不检查STATUS_FORBIDDEN，若连锁中被「禁止令」等宣言则可能错误将受禁卡置入场上当作装备卡；应在eqfilter与eqop/spop处补加not tc:IsForbidden()校验
			Duel.Equip(tp,tc,c,false,true)
			-- 当作装备卡使用给这张卡装备（附加仅能装备给效果所有者c的装备限制）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c77754169.eqlimit)
			tc:RegisterEffect(e1)
			tc:RegisterFlagEffect(77754169,RESET_EVENT+RESETS_STANDARD,0,1)
		end
		-- 结束分步装备流程，触发装备完成相关时点
		Duel.EquipComplete()
	end
end
-- 装备限制Value函数：仅允许装备给本效果的所有者（黑铁G自身）
function c77754169.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 效果②的cost过滤函数：筛选带本卡Flag标记、可作为cost送去墓地且对方场上存在攻击力不低于其原本攻击力怪兽的装备怪兽
function c77754169.tgfilter(c,tp)
	return c:GetFlagEffect(77754169)~=0 and c:IsAbleToGraveAsCost()
		-- 检查对方怪兽区是否存在至少1只攻击力不低于该装备卡原本攻击力（GetTextAttack）的表侧怪兽
		and Duel.IsExistingMatchingCard(c77754169.desfilter,tp,0,LOCATION_MZONE,1,nil,c:GetTextAttack())
end
-- 效果②的破坏筛选函数：筛选攻击力大于等于atk的对方表侧表示怪兽
function c77754169.desfilter(c,atk)
	return c:IsFaceup() and c:IsAttackAbove(atk)
end
-- 效果②的发动代价函数：检查本卡的装备组中是否存在符合tgfilter的怪兽，选择1张并记录其原本攻击力后以cost送去墓地
function c77754169.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipGroup():IsExists(c77754169.tgfilter,1,nil,tp) end
	-- 向玩家发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g=e:GetHandler():GetEquipGroup():FilterSelect(tp,c77754169.tgfilter,1,1,nil,tp)
	e:SetLabel(g:GetFirst():GetTextAttack())
	-- 将选中的装备怪兽以REASON_COST原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果②的发动检测函数：按cost记录的原本攻击力获取对方待破坏怪兽组并登记破坏操作信息
function c77754169.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取对方怪兽区中攻击力不低于e:GetLabel()的表侧表示怪兽组
	local g=Duel.GetMatchingGroup(c77754169.desfilter,tp,0,LOCATION_MZONE,nil,e:GetLabel())
	-- 登记效果信息：将g中的对方怪兽作为待破坏对象
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果②的处理函数：重新获取当前对方场上攻击力不低于e:GetLabel()的表侧怪兽并全部破坏
function c77754169.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新筛选对方怪兽区中攻击力不低于记录值的表侧表示怪兽组
	local g=Duel.GetMatchingGroup(c77754169.desfilter,tp,0,LOCATION_MZONE,nil,e:GetLabel())
	-- 以REASON_EFFECT原因破坏筛选出的全部对方怪兽
	Duel.Destroy(g,REASON_EFFECT)
end
