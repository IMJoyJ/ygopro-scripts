--海晶乙女神流
local s,id,o=GetID()
-- 卡片初始化函数，注册①破坏魔法·陷阱卡效果、②墓地除外送墓并仪式特殊召唤效果以及③手卡发动条件效果
function s.initial_effect(c)
	-- ①：以最多有自己场上的「海晶少女」连接怪兽数量的场上的魔法·陷阱卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。选自己场上1只连接3以上的「海晶少女」连接怪兽送去墓地。那之后，可以从自己的手卡·墓地把1只电子界族·水属性仪式怪兽当作仪式召唤作特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	-- 设置②效果的发动代价为把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- 自己场上有连接3以上的「海晶少女」怪兽存在的场合，这张卡的发动从手卡也能用。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e3:SetCondition(s.handcon)
	c:RegisterEffect(e3)
end
-- 过滤自己场上表侧表示的「海晶少女」连接怪兽，用于统计①效果的最大取对象数
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x12b) and c:IsType(TYPE_LINK)
end
-- ①效果的目标函数：验证场上存在「海晶少女」连接怪兽及可作为对象的魔法·陷阱卡并选择对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc:IsType(TYPE_SPELL+TYPE_TRAP) and chkc~=c end
	-- 发动检查：确认自己怪兽区存在至少1只表侧表示的「海晶少女」连接怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 发动检查：确认场上存在至少1张除这张卡以外的魔法·陷阱卡可作为对象
		and Duel.IsExistingTarget(Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,TYPE_SPELL+TYPE_TRAP) end
	-- 统计自己怪兽区表侧表示的「海晶少女」连接怪兽数量作为取对象上限ct
	local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE,0,nil)
	-- 向发动玩家发送选择要破坏的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 在双方场上选择1至ct张除这张卡以外的魔法·陷阱卡作为对象
	local sg=Duel.SelectTarget(tp,Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,c,TYPE_SPELL+TYPE_TRAP)
	-- 登记破坏已选定对象卡sg的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ①效果的处理函数：把仍在连锁中且仍在场上的对象魔法·陷阱卡破坏
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取所有与当前连锁仍有联系且仍在场上的对象卡片组
	local g=Duel.GetTargetsRelateToChain():Filter(Card.IsOnField,nil)
	if g:GetCount()>0 then
		-- 以效果将对象卡片组g破坏
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- 过滤②效果可送去墓地的卡：自己场上表侧表示且连接3以上的「海晶少女」连接怪兽
function s.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x12b) and c:IsLinkAbove(3) and c:IsAllCardTypes(TYPE_LINK+TYPE_MONSTER)
		and c:IsAbleToGrave()
end
-- ②效果的目标函数：检查自己场上是否存在符合送墓条件的怪兽并登记送去墓地操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己场上存在可送去墓地的连接3以上「海晶少女」连接怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 登记将自己场上1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
end
-- 过滤②效果可当作仪式召唤特殊召唤的怪兽：电子界族·水属性仪式怪兽
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_RITUAL)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
-- ②效果的处理函数：选自己场上1只连接3以上「海晶少女」连接怪兽送去墓地，之后可选从手卡·墓地把1只电子界族·水属性仪式怪兽当作仪式召唤作特殊召唤
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择要送去墓地的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1只连接3以上的「海晶少女」连接怪兽
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 以效果将选中的怪兽送去墓地，并确认其确实进入墓地
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
		-- 检查自己怪兽区是否仍有可用的特殊召唤空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己的手卡·墓地中是否存在不受王家长眠之谷影响的电子界族·水属性仪式怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
		-- 询问发动玩家是否要进行后续的仪式召唤特殊召唤操作
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		-- 向发动玩家发送选择要特殊召唤的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己的手卡·墓地选择1只符合条件的仪式怪兽
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
		if sg:GetCount()>0 then
			local tc=sg:GetFirst()
			-- 中断效果处理时点，使送去墓地与后续仪式召唤视为不同时处理
			Duel.BreakEffect()
			-- 将选中的怪兽以表侧表示当作仪式召唤特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
			tc:CompleteProcedure()
		end
	end
end
-- 过滤手卡发动条件所需的怪兽：自己场上表侧表示且连接3以上的「海晶少女」怪兽
function s.hcfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x12b) and c:IsLinkAbove(3)
end
-- 手卡发动条件判定函数：判断自己怪兽区是否存在连接3以上的「海晶少女」怪兽
function s.handcon(e)
	-- 检查控制者自己的怪兽区是否存在至少1只满足条件的连接3以上「海晶少女」怪兽
	return Duel.IsExistingMatchingCard(s.hcfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
