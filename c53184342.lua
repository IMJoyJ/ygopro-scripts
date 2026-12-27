--ドラグニティアームズ－グラム
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡在手卡·墓地存在的场合，从自己墓地把2只其他的龙族·鸟兽族怪兽除外才能发动。这张卡特殊召唤。
-- ②：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果无效化，那个攻击力下降自己场上的装备卡数量×1000。
-- ③：对方怪兽被战斗破坏送去墓地时才能发动。那怪兽当作装备魔法卡使用给这张卡装备。
function c53184342.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在的场合，从自己墓地把2只其他的龙族·鸟兽族怪兽除外才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(53184342,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,53184342)
	e1:SetCost(c53184342.spcost)
	e1:SetTarget(c53184342.sptg)
	e1:SetOperation(c53184342.spop)
	c:RegisterEffect(e1)
	-- ②：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果无效化，那个攻击力下降自己场上的装备卡数量×1000。【缺陷/YGO307】效果处理中的 e2 (EFFECT_DISABLE_EFFECT) 缺少 SetValue(RESET_TURN_SET)，详见诊断项。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(53184342,1))
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,53184343)
	e2:SetTarget(c53184342.distg)
	e2:SetOperation(c53184342.disop)
	c:RegisterEffect(e2)
	-- ③：对方怪兽被战斗破坏送去墓地时才能发动。那怪兽当作装备魔法卡使用给这张卡装备。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetCountLimit(1,53184344)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c53184342.eqcon)
	e3:SetTarget(c53184342.eqtg)
	e3:SetOperation(c53184342.eqop)
	c:RegisterEffect(e3)
end
-- ①效果代价过滤条件：检查卡片是否可作为代价除外，且种族为龙族或鸟兽族
function c53184342.spcostfilter(c)
	return c:IsAbleToRemoveAsCost() and c:IsRace(RACE_DRAGON+RACE_WINDBEAST)
end
-- ①效果的发动代价函数：从自己墓地除外2只其他的龙族·鸟兽族怪兽
function c53184342.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少2只除这张卡自身以外的龙族·鸟兽族且可作为代价除外的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c53184342.spcostfilter,tp,LOCATION_GRAVE,0,2,e:GetHandler()) end
	-- 向自己提示「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择2只除这张卡自身以外的龙族·鸟兽族怪兽
	local sg=Duel.SelectMatchingCard(tp,c53184342.spcostfilter,tp,LOCATION_GRAVE,0,2,2,e:GetHandler())
	-- 将选中的2只怪兽以表侧表示作为代价除外
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
end
-- ①效果的目标检查函数：检查自己怪兽区是否有空位且这张卡能被特殊召唤
function c53184342.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的操作信息：预计将这张卡本身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若这张卡仍与效果关联，则将其以表侧表示特殊召唤到自己场上
function c53184342.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡自身以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ②效果的目标过滤条件：表侧表示且未被无效的效果怪兽，或者在自己场上有装备卡时攻击力大于0的表侧表示怪兽
function c53184342.disfilter(c,eq)
	-- 判定该怪兽是否满足可选为②效果对象的条件（可被无效效果，或存在装备卡时攻击力大于0）
	return aux.NegateMonsterFilter(c) or eq and c:IsFaceup() and c:GetAttack()>0
end
-- ②效果的取对象函数：根据自己场上是否有装备卡决定合法目标，选择场上1只表侧表示怪兽为对象
function c53184342.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查自己场上是否存在装备卡
	local eq=Duel.IsExistingMatchingCard(c53184342.eqfilter,tp,LOCATION_ONFIELD,0,1,nil)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c53184342.disfilter(chkc,eq) end
	-- 检查场上是否存在至少1只满足条件的表侧表示怪兽作为对象
	if chk==0 then return Duel.IsExistingTarget(c53184342.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,eq) end
	-- 向自己提示「请选择要无效的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 选择场上1只满足条件的表侧表示怪兽作为对象
	Duel.SelectTarget(tp,c53184342.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,eq)
end
-- 装备卡计数过滤条件：表侧表示或正在装备怪兽，且卡片类型为装备卡
function c53184342.eqfilter(c)
	return (c:IsFaceup() or c:GetEquipTarget()) and c:IsType(TYPE_EQUIP)
end
-- ②效果的处理函数：若对象仍表侧存在且关联效果，则无效其效果并按自己场上装备卡数量×1000降低其攻击力
function c53184342.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第1张对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 那只怪兽的效果无效化（单卡层面无效其永续等效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果无效化（使发动的效果无效）；【缺陷/YGO307】此处缺少 e2:SetValue(RESET_TURN_SET)，详见第82行诊断注释
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO307】e2 设置 EFFECT_DISABLE_EFFECT 但缺少 e2:SetValue(RESET_TURN_SET)。根据 ocgcore processor.cpp（2060-2068、4109-4115 行），目标怪兽发动效果时引擎生成的 EFFECT_DISABLE_CHAIN 其 reset_flag 为 [RESET_CHAIN|]RESET_EVENT|deffect->get_value()，未设 Value 时 get_value() 返回 0；若目标怪兽在发动效果时被连锁盖成里侧表示，其已发动的效果无法正确随 RESET_TURN_SET 解除无效。应在注册前补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 统计自己场上的装备卡数量
		local ct=Duel.GetMatchingGroupCount(c53184342.eqfilter,tp,LOCATION_ONFIELD,0,nil)
		if ct>0 then
			-- 那个攻击力下降自己场上的装备卡数量×1000
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_UPDATE_ATTACK)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetValue(-ct*1000)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
end
-- ③效果触发条件过滤：被战斗破坏送去墓地、原本控制者为对方的怪兽
function c53184342.cfilter(c,tp)
	return c:IsReason(REASON_BATTLE) and c:IsLocation(LOCATION_GRAVE) and c:IsPreviousControler(1-tp) and c:IsType(TYPE_MONSTER)
end
-- ③效果的发动条件函数：检查事件组中是否存在满足条件的对方怪兽
function c53184342.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c53184342.cfilter,1,nil,tp)
end
-- 装备合法性检查过滤：未禁止使用且满足自己魔法与陷阱区域的唯一性限制
function c53184342.chkfilter(c,tp)
	return not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- ③效果目标过滤：之前在怪兽区、原本控制者为对方、因战斗破坏送去墓地且可合法装备到魔陷区的怪兽
function c53184342.filter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(1-tp)
		and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE) and c53184342.chkfilter(c,tp)
end
-- ③效果的目标检查函数：筛选符合条件的战斗破坏怪兽，确认魔陷区空位足够并将其设为广义对象
function c53184342.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(c53184342.filter,nil,tp)
	-- 检查符合条件的怪兽数量大于0且自己魔法与陷阱区域空位足够容纳全部怪兽
	if chk==0 then return #g>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>=#g end
	-- 将这些被战斗破坏送去墓地的对方怪兽记录为连锁对象
	Duel.SetTargetCard(g)
end
-- ③效果的处理函数：经王家长眠之谷过滤后，在魔陷区空位范围内将这些怪兽当作装备魔法卡装备给这张卡
function c53184342.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取连锁对象中仍与效果关联且通过王家长眠之谷与装备唯一性检查的怪兽组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e):Filter(aux.NecroValleyFilter(c53184342.chkfilter),nil,tp)
	-- 获取自己魔法与陷阱区域当前的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if c:IsFaceup() and c:IsRelateToEffect(e) and #g>0 and ft>0 then
		local sg=nil
		if #g>ft then
			sg=g:Select(tp,ft,ft,nil)
		else
			sg=g
		end
		local tc=sg:GetFirst()
		while tc do
			-- 以分步装备方式将目标怪兽装备给这张卡
			if Duel.Equip(tp,tc,c,true,true) then
				-- 赋予装备限制效果：该卡当作装备魔法卡使用，只能装备给这张卡（神怒剑）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(c53184342.eqlimit)
				tc:RegisterEffect(e1)
			end
			tc=sg:GetNext()
		end
		-- 完成分步装备流程并触发相关时点
		Duel.EquipComplete()
	end
end
-- 装备限制判定函数：仅允许装备给效果所有者（神怒剑自身）
function c53184342.eqlimit(e,c)
	return e:GetOwner()==c
end
