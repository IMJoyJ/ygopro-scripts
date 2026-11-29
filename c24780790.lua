--Chaospawn Bishop
local s,id,o=GetID()
if not CATEGORY_DECK_SPSUMMON then
	CATEGORY_DECK_SPSUMMON=0x800000000
end
-- 初始化卡片效果：注册本卡作为同调素材时可视作非调整的效果，以及召唤·特殊召唤成功时触发的效果
function s.initial_effect(c)
	-- 把场上的这张卡作为同调素材的场合，可以把这张卡当作调整以外的怪兽使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_NONTUNER)
	e1:SetValue(s.tnval)
	c:RegisterEffect(e1)
	-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从自己的手卡·卡组·墓地把1只「Chaospawn Bishop」（同名卡）特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_GRAVE_SPSUMMON+CATEGORY_DECK_SPSUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 非调整判定值函数：确认此卡与同调召唤的怪兽属于同一控制者时，允许把这张卡当作非调整使用
function s.tnval(e,c)
	return e:GetHandler():IsControler(c:GetControler())
end
-- 过滤条件：卡名与本卡相同且可以特殊召唤的怪兽
function s.filter(c,e,tp)
	return c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标检查与信息登记：检查怪兽区有空位且手卡·卡组·墓地存在可特召的同名怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡·卡组·墓地是否存在可以特殊召唤的同名怪兽
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记从自己手卡·卡组·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE)
end
-- ①效果的效果处理：特召1只同名怪兽并将其属性变为光属性，同时施加本回合的特殊召唤限制
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有可用空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己发送「请选择要特殊召唤的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡·卡组·墓地选择1只不受王家长眠之谷影响的同名怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 若成功选中且表侧表示特殊召唤了该怪兽
		if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
			local tc=g:GetFirst()
			-- 这个效果特殊召唤的怪兽在场上表侧表示存在期间属性变为光属性。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(ATTRIBUTE_LIGHT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1,true)
		end
	end
	-- 这个效果发动后，直到回合结束时自己不是光·暗属性怪兽不能特殊召唤，从额外卡组不是同调怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册持续到回合结束的特殊召唤限制效果
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制条件：禁止从额外卡组特召同调以外的怪兽，且禁止特召光·暗属性以外的怪兽
function s.splimit(e,c)
	return not c:IsType(TYPE_SYNCHRO) and c:IsLocation(LOCATION_EXTRA) or not c:IsAttribute(ATTRIBUTE_DARK+ATTRIBUTE_LIGHT)
end
