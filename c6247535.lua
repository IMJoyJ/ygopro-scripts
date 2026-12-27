--ヴァレルロード・X・ドラゴン
-- 效果：
-- 龙族·暗属性4星怪兽×2
-- ①：超量召唤的这张卡不会成为其他怪兽的效果的对象。
-- ②：1回合1次，把这张卡1个超量素材取除，以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力·守备力下降600。那之后，可以从自己墓地选1只「枪管」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段除外。这个效果的发动后，直到回合结束时自己不能把怪兽特殊召唤，不能直接攻击。
function c6247535.initial_effect(c)
	-- 用2只4星龙族·暗属性怪兽作为超量素材来设置超量召唤手续。
	aux.AddXyzProcedure(c,c6247535.mfilter,4,2)
	c:EnableReviveLimit()
	-- ①：超量召唤的这张卡不会成为其他怪兽的效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c6247535.econ)
	e1:SetValue(c6247535.efilter)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除，以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力·守备力下降600。那之后，可以从自己墓地选1只「枪管」怪兽特殊召唤。（【脚本缺陷/YGO265】e2:SetCategory未声明CATEGORY_GRAVE_SPSUMMON且target未调用SetOperationInfo标注LOCATION_GRAVE，会导致《屋敷童》《闭锁世界的冥神》等无法连锁）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(6247535,0))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetCost(c6247535.cost)
	e2:SetTarget(c6247535.target)
	e2:SetOperation(c6247535.operation)
	c:RegisterEffect(e2)
end
-- 超量素材过滤函数：筛选种族为龙族且属性为暗属性的怪兽。
function c6247535.mfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK)
end
-- ①效果的适用条件：确认这张卡是以超量召唤的方式出场。
function c6247535.econ(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①效果的值过滤函数：对发动源不是这张卡自身且属于怪兽效果的对象生效。
function c6247535.efilter(e,re,rp)
	return re:GetHandler()~=e:GetHandler() and re:IsActiveType(TYPE_MONSTER)
end
-- ②效果的发动代价：确认并取除这张卡的1个超量素材（以REASON_COST原因）。
function c6247535.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动检查与取对象函数：确认并选择场上1只表侧表示怪兽作为效果对象。（注：此处缺失了针对墓地特召的Duel.SetOperationInfo标注）
function c6247535.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动条件检查：确认双方怪兽区域是否存在至少1只表侧表示且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家发送“请选择效果的对象”的选卡提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从双方怪兽区域选择1只表侧表示怪兽作为当前连锁的对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 墓地特殊召唤过滤函数：筛选卡名含有「枪管」(0x10f)且能以当前效果通常特殊召唤的怪兽。
function c6247535.spfilter(c,e,tp)
	return c:IsSetCard(0x10f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的处理函数：使对象怪兽攻守各下降600，随后可从自己墓地选1只「枪管」怪兽特殊召唤并注册结束阶段除外效果，最后施加本回合不能特召与不能直接攻击的限制。
function c6247535.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and not tc:IsImmuneToEffect(e) then
		-- 那只怪兽的攻击力·守备力下降600。（注册持续到标准重置条件的攻击力下降600效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
		-- 获取自己墓地中满足条件且不受「王家长眠之谷」影响的「枪管」怪兽组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c6247535.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
		-- 判断墓地中存在可特殊召唤的「枪管」怪兽，且自己怪兽区域仍有可用空位。
		if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 询问玩家是否从自己墓地特殊召唤「枪管」怪兽。
			and Duel.SelectYesNo(tp,aux.Stringid(6247535,1)) then  --"是否特殊召唤？"
			-- 中断当前效果，使之后的特殊召唤处理与前面的攻守下降视为不同时处理。
			Duel.BreakEffect()
			-- 向玩家发送“请选择要特殊召唤的卡”的选卡提示消息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tc=g:Select(tp,1,1,nil):GetFirst()
			-- 将所选的「枪管」怪兽表侧表示特殊召唤到自己场上。【真实脚本缺陷/YGO265】本效果处理中包含非取对象从墓地特殊召唤怪兽，但e2未声明CATEGORY_GRAVE_SPSUMMON，且target中未调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)标注墓地特召信息；实际影响是《屋敷童》《闭锁世界的冥神》等针对“包含从墓地特殊召唤怪兽的效果”的卡片无法正常连锁；正确做法是在e2:SetCategory中加入CATEGORY_GRAVE_SPSUMMON，并在target中补充对应SetOperationInfo。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			local fid=c:GetFieldID()
			tc:RegisterFlagEffect(6247535,RESET_EVENT+RESETS_STANDARD,0,1,fid)
			-- 这个效果特殊召唤的怪兽在结束阶段除外。（为该怪兽注册结束阶段触发的除外连续效果）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			e3:SetCode(EVENT_PHASE+PHASE_END)
			e3:SetCountLimit(1)
			e3:SetLabel(fid)
			e3:SetLabelObject(tc)
			e3:SetCondition(c6247535.rmcon)
			e3:SetOperation(c6247535.rmop)
			-- 向当前玩家注册结束阶段将特殊召唤怪兽除外的场上连续效果。
			Duel.RegisterEffect(e3,tp)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不能把怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	-- 向当前玩家注册直到回合结束时不能特殊召唤怪兽的玩家限制效果。
	Duel.RegisterEffect(e1,tp)
	-- 不能直接攻击。（注册直到回合结束时自己怪兽不能直接攻击的场上限制效果）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e2:SetProperty(EFFECT_FLAG_OATH+EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 向当前玩家注册直到回合结束时不能直接攻击的限制效果。
	Duel.RegisterEffect(e2,tp)
end
-- 结束阶段除外效果的条件函数：检查标记标签是否仍与记录的fid一致，若已离场等导致不一致则重置效果。
function c6247535.rmcon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabelObject():GetFlagEffectLabel(6247535)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段除外效果的处理函数：取得所记录的怪兽并将其表侧表示除外。
function c6247535.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 以效果原因将记录的特殊召唤怪兽表侧表示除外。
	Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
end
