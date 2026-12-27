--寄生虫パラノイド
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以场上1只表侧表示怪兽为对象才能发动。这张卡从手卡当作装备卡使用给那只怪兽装备。装备怪兽种族变成昆虫族，不能向昆虫族怪兽攻击，昆虫族怪兽为对象发动的装备怪兽的效果无效化。这个效果在对方回合也能发动。
-- ②：当作装备卡使用的这张卡被送去墓地的场合才能发动。从手卡把1只7星以上的昆虫族怪兽无视召唤条件特殊召唤。
function c14457896.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以场上1只表侧表示怪兽为对象才能发动。这张卡从手卡当作装备卡使用给那只怪兽装备。装备怪兽种族变成昆虫族，不能向昆虫族怪兽攻击，昆虫族怪兽为对象发动的装备怪兽的效果无效化。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(14457896,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,14457896)
	e1:SetTarget(c14457896.eqtg)
	e1:SetOperation(c14457896.eqop)
	c:RegisterEffect(e1)
	-- ②：当作装备卡使用的这张卡被送去墓地的场合才能发动。从手卡把1只7星以上的昆虫族怪兽无视召唤条件特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(14457896,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c14457896.spcon)
	e2:SetTarget(c14457896.sptg)
	e2:SetOperation(c14457896.spop)
	c:RegisterEffect(e2)
end
-- ①效果的对象校验与发动条件检查函数：转移对象时校验为场上表侧表示怪兽；发动前检查自己魔法与陷阱区域有空位且场上存在表侧表示怪兽
function c14457896.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 判断自己魔法与陷阱区域是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 判断双方怪兽区域是否存在至少1只表侧表示怪兽可作为装备对象
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示自己选择要装备对象的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方怪兽区域选择1只表侧表示怪兽作为本效果的对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- ①效果的结算处理函数：确认自身与对象仍与效果关联且表侧表示、己方魔陷区有空位后，将自身当作装备卡装备给对象并赋予变种族、限制攻击、无效效果及当前攻击无效的持续效果；否则将自身送去墓地
function c14457896.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取①效果发动时选中的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 判断己方魔陷区是否已无空位、对象是否变为里侧表示，或对象已不再与本效果关联
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 装备不成立时，以效果为原因将这张卡送去墓地并结束处理
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡当作装备卡使用装备给目标怪兽
	Duel.Equip(tp,c,tc)
	-- （装备卡的装备对象限制：仅能装备给本次发动时选中的那只怪兽）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c14457896.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 装备怪兽种族变成昆虫族
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_CHANGE_RACE)
	e2:SetValue(RACE_INSECT)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
	-- （装备怪兽）不能向昆虫族怪兽攻击
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e3:SetValue(c14457896.atlimit)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e3)
	-- 若被装备的怪兽正是当前的攻击怪兽
	if tc==Duel.GetAttacker() then
		local bc=tc:GetBattleTarget()
		if bc~=nil and bc:IsFaceup() and bc:IsRace(RACE_INSECT) then
			-- 若其攻击对象是表侧表示昆虫族怪兽，则立即无效此次攻击
			Duel.NegateAttack()
		end
	end
	-- 昆虫族怪兽为对象发动的装备怪兽的效果无效化。（注意：其条件函数 discon 存在脚本缺陷，误用 Duel.IsChainNegatable 而非 Duel.IsChainDisablable）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAIN_SOLVING)
	e4:SetRange(LOCATION_SZONE)
	e4:SetLabelObject(tc)
	e4:SetCondition(c14457896.discon)
	e4:SetOperation(c14457896.disop)
	e4:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e4)
end
-- 装备限制判定函数：只允许装备给 LabelObject 记录的那只目标怪兽
function c14457896.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 攻击对象限制判定函数：禁止装备怪兽选择表侧表示昆虫族怪兽作为攻击对象
function c14457896.atlimit(e,c)
	return c:IsRace(RACE_INSECT) and c:IsFaceup()
end
-- 效果无效过滤函数：判定目标卡是否是与该效果仍有关联的表侧表示昆虫族怪兽
function c14457896.disfilter(c,re)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup() and c:IsRace(RACE_INSECT) and c:IsRelateToEffect(re)
end
-- 连锁处理时判定函数：检查发动该连锁的卡是否为装备怪兽、是否取对象且对象中存在与效果关联的表侧昆虫族怪兽（注意：末尾误用 Duel.IsChainNegatable）
function c14457896.discon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local rc=re:GetHandler()
	if not tc or rc~=tc then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取连锁 ev 中指定的对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 【真实脚本缺陷/YGO347】确认对象中存在表侧昆虫族怪兽后错误调用 Duel.IsChainNegatable(ev) 检查“发动能否被无效”（EFFECT_CANNOT_INACTIVATE），但 disop 实际执行的是 Duel.NegateEffect(ev)（无效效果，检查 EFFECT_CANNOT_DISEFFECT）；若对方效果免疫发动无效但可被效果无效会被误放过，反之则会在无法无效时多余触发，应改用 Duel.IsChainDisablable(ev)
	return g and g:IsExists(c14457896.disfilter,1,nil,re) and Duel.IsChainNegatable(ev)
end
-- 无效化处理函数：将满足条件的装备怪兽效果的连锁效果无效
function c14457896.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁序号 ev 的效果无效（不无效发动）
	Duel.NegateEffect(ev)
end
-- ②效果的发动条件函数：判定这张卡从魔法与陷阱区域送去墓地且之前曾装备于怪兽
function c14457896.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:GetPreviousEquipTarget()
end
-- 特殊召唤过滤函数：筛选手卡中7星以上的昆虫族怪兽，且能被本效果无视召唤条件（仍检查苏生限制）特殊召唤
function c14457896.spfilter(c,e,tp)
	return c:IsRace(RACE_INSECT) and c:IsLevelAbove(7) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ②效果的目标检查函数：检查自己怪兽区域是否有空位且手卡存在符合条件的昆虫族怪兽，并登记特殊召唤操作信息
function c14457896.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判断自己怪兽区域是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 判断手卡是否存在至少1只满足条件的7星以上昆虫族怪兽
		and Duel.IsExistingMatchingCard(c14457896.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的结算处理函数：确认怪兽区仍有空位后，从手卡选择1只符合条件的7星以上昆虫族怪兽并无视召唤条件特殊召唤
function c14457896.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区域已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只7星以上的昆虫族怪兽
	local g=Duel.SelectMatchingCard(tp,c14457896.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽无视召唤条件以表侧表示特殊召唤到自己怪兽区域
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
