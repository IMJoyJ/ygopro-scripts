--幻煌龍の螺旋絞
-- 效果：
-- 通常怪兽才能装备。「幻煌龙的螺旋绞」的②的效果1回合只能使用1次。
-- ①：装备怪兽的攻击力上升500。
-- ②：装备怪兽战斗破坏对方怪兽时才能发动。从自己的手卡·卡组·墓地选1只「幻煌龙 螺旋」特殊召唤，这张卡给那只怪兽装备。那之后，给与对方1000伤害。
function c75702749.initial_effect(c)
	-- 通常怪兽才能装备。（卡发动时取双方场上1只表侧表示的通常怪兽为对象并装备此卡）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c75702749.target)
	e1:SetOperation(c75702749.operation)
	c:RegisterEffect(e1)
	-- 通常怪兽才能装备。（注册装备对象限制：只允许装备给通常怪兽）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c75702749.eqlimit)
	c:RegisterEffect(e2)
	-- ①：装备怪兽的攻击力上升500。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(500)
	c:RegisterEffect(e3)
	-- ②：装备怪兽战斗破坏对方怪兽时才能发动。从自己的手卡·卡组·墓地选1只「幻煌龙 螺旋」特殊召唤，这张卡给那只怪兽装备。那之后，给与对方1000伤害。（含1回合1次的使用次数限制）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(75702749,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,75702749)
	e4:SetCondition(c75702749.spcon)
	e4:SetTarget(c75702749.sptg)
	e4:SetOperation(c75702749.spop)
	c:RegisterEffect(e4)
end
-- 装备限制回调函数：限定只有通常怪兽才能装备此卡。
function c75702749.eqlimit(e,c)
	return c:IsType(TYPE_NORMAL)
end
-- 过滤函数：筛选表侧表示的通常怪兽。
function c75702749.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_NORMAL)
end
-- 发动条件与对象选择函数：从双方怪兽区选择1只表侧表示通常怪兽为对象，并登记自身装备的操作信息。
function c75702749.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c75702749.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只可成为对象的表侧表示通常怪兽。
	if chk==0 then return Duel.IsExistingTarget(c75702749.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示发动玩家选择要装备的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方怪兽区选择1只表侧表示通常怪兽作为取对象目标。
	Duel.SelectTarget(tp,c75702749.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：将这张卡本身作为装备操作的对象登记为 CATEGORY_EQUIP。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 卡发动时的结算函数：若此卡与对象怪兽均仍与效果有联系且对象保持表侧表示，则将此卡装备给该怪兽。
function c75702749.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果发动时选取的1只表侧表示通常怪兽对象。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽。
		Duel.Equip(tp,c,tc)
	end
end
-- ②效果的发动条件函数：仅在当前装备怪兽处于战斗破坏怪兽事件组 eg 中时返回真；【脚本缺陷/YGO398】未校验被破坏怪兽是否为对方怪兽或装备怪兽控制者。
function c75702749.spcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 【真实脚本缺陷/YGO398】卡文写明「战斗破坏对方怪兽」，但装备限制未限定为己方怪兽且此处仅判断 ec 与 eg:IsContains(ec)，未校验被破坏怪兽原控制者是否为对方（如 ec:GetBattleTarget():IsPreviousControler(1-tp) 或限定己方装备）；装备给对方怪兽或控制权转移后破坏己方怪兽时会误触发②效果。
	return ec and eg:IsContains(ec)
end
-- 过滤函数：筛选卡名为「幻煌龙 螺旋」(56649609) 且可被特殊召唤的怪兽。
function c75702749.spfilter(c,e,tp)
	return c:IsCode(56649609) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查与信息登记函数：检查自己怪兽区有空位且手卡·卡组·墓地存在可特召的「幻煌龙 螺旋」。
function c75702749.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个可用空格用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查自己手卡·卡组·墓地是否存在至少1只可被特殊召唤的「幻煌龙 螺旋」。
		and Duel.IsExistingMatchingCard(c75702749.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡·卡组·墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
	-- 设置操作信息：预计将这张卡本身进行装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
	-- 设置操作信息：预计给与对方1000点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
-- ②效果结算函数：从手卡·卡组·墓地（应用王家长眠之谷过滤）选1只「幻煌龙 螺旋」以分步特召方式登场并装备此卡，完成后中断效果并给与对方1000点伤害。
function c75702749.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 结算时再次检查自己怪兽区域是否仍有可用空格，若无则不处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示发动玩家选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·卡组·墓地选择1只「幻煌龙 螺旋」（经 aux.NecroValleyFilter 排除受王家长眠之谷影响的墓地卡）。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c75702749.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		-- 以分步特殊召唤方式将选出的「幻煌龙 螺旋」在自己场上表侧表示特殊召唤。
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			-- 在特殊召唤完成前将这张卡装备给刚刚特召出来的「幻煌龙 螺旋」。
			Duel.Equip(tp,c,tc)
			-- 结束分步特殊召唤过程并统一触发相关召唤时点。
			Duel.SpecialSummonComplete()
			-- 中断当前效果处理，使后续给与伤害视为与前面的特殊召唤·装备不同时处理。
			Duel.BreakEffect()
			-- 给与对方玩家1000点效果伤害。
			Duel.Damage(1-tp,1000,REASON_EFFECT)
		end
	end
end
