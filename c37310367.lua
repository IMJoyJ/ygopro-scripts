--ロックアウト・ガードナー
-- 效果：
-- ①：对方怪兽的直接攻击宣言时才能发动。这张卡从手卡攻击表示特殊召唤。这个效果特殊召唤的这张卡在这个回合不会被战斗破坏。
-- ②：只以自己场上的电子界族怪兽1只为对象的对方场上的怪兽的效果发动时才能发动。那只自己的电子界族怪兽和那只对方怪兽的效果直到回合结束时无效化。
function c37310367.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时才能发动。这张卡从手卡攻击表示特殊召唤。这个效果特殊召唤的这张卡在这个回合不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(37310367,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c37310367.spcon)
	e1:SetTarget(c37310367.sptg)
	e1:SetOperation(c37310367.spop)
	c:RegisterEffect(e1)
	-- ②：只以自己场上的电子界族怪兽1只为对象的对方场上的怪兽的效果发动时才能发动。那只自己的电子界族怪兽和那只对方怪兽的效果直到回合结束时无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(37310367,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c37310367.discon)
	e2:SetTarget(c37310367.distg)
	e2:SetOperation(c37310367.disop)
	c:RegisterEffect(e2)
end
-- e1的发动条件：检查当前攻击怪兽的控制者是否为对方，且攻击对象为空（即直接攻击宣言）
function c37310367.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断攻击怪兽不属于自己且没有指定攻击对象（直接攻击）
	return Duel.GetAttacker():GetControler()~=tp and Duel.GetAttackTarget()==nil
end
-- e1的目标处理函数：检查自己怪兽区域有空位且这张卡可以从手卡表侧攻击表示特殊召唤，并登记特召操作信息
function c37310367.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区域是否存在可用空格（大于0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 登记操作信息：特殊召唤这张卡1张
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- e1的效果处理函数：确认这张卡仍与效果有联系并将其表侧攻击表示特殊召唤，成功后赋予其回合结束前不会被战斗破坏的效果
function c37310367.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡仍与效果保持联系，且以表侧攻击表示特殊召唤成功
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_ATTACK)~=0 then
		-- 这个效果特殊召唤的这张卡在这个回合不会被战斗破坏。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- e2的发动条件：对方场上怪兽发动了取对象效果，且对象有且仅有自己场上1只表侧表示的电子界族怪兽，同时将那只电子界族怪兽存入LabelObject
function c37310367.discon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取被连锁效果ev的所有对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if not g or g:GetCount()~=1 then return false end
	local tc=g:GetFirst()
	e:SetLabelObject(tc)
	return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsLocation(LOCATION_MZONE)
		and tc:IsControler(tp) and tc:IsFaceup() and tc:IsRace(RACE_CYBERSE) and tc:IsLocation(LOCATION_MZONE)
end
-- e2的目标处理函数：将LabelObject中保存的自己电子界族怪兽与对方发动效果的怪兽作为广义对象绑定到本连锁，并登记无效操作信息
function c37310367.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetLabelObject()
	if chk==0 then return true end
	local g=Group.FromCards(tc,re:GetHandler())
	-- 将这2只怪兽设置为当前连锁的对象卡片组（广义对象）
	Duel.SetTargetCard(g)
	-- 登记操作信息：将这2只怪兽的效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,2,0,0)
end
-- e2处理时的过滤函数：确认卡片仍为表侧表示且仍与当前效果保持联系
function c37310367.disfilter(c,e)
	return c:IsFaceup() and c:IsRelateToEffect(e)
end
-- e2的效果处理函数：确认2只对象均仍在场表侧表示且身份符合条件后，循环对双方各施加回合结束前无效其效果与连锁的效果
function c37310367.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁绑定的对象卡并过滤出仍表侧表示且与效果保持联系的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c37310367.disfilter,nil,e)
	if g:GetCount()<2 then return end
	local rc=re:GetHandler()
	local sc=g:GetFirst()
	if sc==rc then sc=g:GetNext() end
	if sc:IsControler(tp) and sc:IsRace(RACE_CYBERSE) and rc:IsControler(1-tp) then
		sc=g:GetFirst()
		while sc do
			-- 使该怪兽相关的连锁在变为里侧表示或离场前均无效化
			Duel.NegateRelatedChain(sc,RESET_TURN_SET)
			-- 那只自己的电子界族怪兽和那只对方怪兽的效果直到回合结束时无效化。（施加EFFECT_DISABLE，禁用其效果）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e1)
			-- 那只自己的电子界族怪兽和那只对方怪兽的效果直到回合结束时无效化。（施加EFFECT_DISABLE_EFFECT，禁用其发动过的连锁效果；注：第84行缺少SetValue(RESET_TURN_SET)，详见id 22）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 真实脚本缺陷（YGO307）：EFFECT_DISABLE_EFFECT缺少e2:SetValue(RESET_TURN_SET)。经核查ocgcore/processor.cpp（2060-2068、4109-4117行），引擎在生成EFFECT_DISABLE_CHAIN时使用deffect->get_value()拼接reset_flag；缺少SetValue(RESET_TURN_SET)会导致该怪兽在发动效果后变为里侧表示（如被「月之书」盖放）时，派生的EFFECT_DISABLE_CHAIN无法在翻转里侧时正确重置，仍可能错误无效化其效果（且与第76行Duel.NegateRelatedChain(sc,RESET_TURN_SET)意图不一致）。正确写法：补上e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e2)
			sc=g:GetNext()
		end
	end
end
