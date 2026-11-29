--海晶乙女アズリー
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤·特召时从卡组特召怪兽(e1/e2)以及墓地除外给「海晶少女」连接怪兽装备(e3)的效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤·特殊召唤成功的场合才能发动。从卡组把1只攻击力1000以下的电子界族·水属性怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 为这张卡注册合并延迟事件监听，使同一连锁中的多次特殊召唤只触发一次事件
	local code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_SPSUMMON_SUCCESS)
	-- ②：自己把「海晶少女」连接怪兽连接召唤的场合，把墓地的这张卡除外才能发动。从自己墓地选1只「海晶少女」怪兽给那之内的1只连接召唤的怪兽装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(code)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.eqcon)
	-- 设置②效果的发动代价为将墓地的这张卡除外
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选攻击力1000以下、水属性、电子界族且可特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsAttackBelow(1000)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动检查与信息设置：确认怪兽区有空位且卡组有符合条件的怪兽，并设置特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查卡组中是否存在满足条件的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置当前连锁包含从卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 特殊召唤限制函数：禁止特殊召唤水属性以外的怪兽
function s.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_WATER)
end
-- ①效果的处理：从卡组选1只符合条件的怪兽特殊召唤，并在本回合施加只能特召水属性怪兽的限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向玩家发送选择特殊召唤怪兽的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只符合条件的怪兽
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是水属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册持续到回合结束的特殊召唤属性限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 过滤函数：筛选由自己连接召唤且表侧表示在怪兽区的「海晶少女」连接怪兽
function s.lkfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_LINK) and c:IsSetCard(0x12b)
		and c:IsType(TYPE_LINK) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE)
end
-- ②效果的发动条件：检查事件组中是否存在自己连接召唤的「海晶少女」连接怪兽
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.lkfilter,1,nil,tp)
end
-- 过滤函数：筛选未被禁止效果影响的「海晶少女」怪兽卡作为装备对象
function s.eqfilter(c)
	return c:IsSetCard(0x12b) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
-- ②效果的发动检查、选定怪兽及信息设置：确认魔陷区有空位且墓地有其他「海晶少女」怪兽
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查墓地除自身外是否存在满足装备条件的「海晶少女」怪兽
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	local g=eg:Filter(s.lkfilter,nil,tp)
	if g:GetCount()==1 then
		-- 若仅连接召唤了1只符合条件的怪兽，直接将其设为连锁处理对象
		Duel.SetTargetCard(g:GetFirst())
	else
		-- 向玩家发送选择效果对象的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		local tc=g:Select(tp,1,1,nil):GetFirst()
		-- 为选定的连接怪兽播放被选为对象的提示动画
		Duel.HintSelection(Group.FromCards(tc))
		-- 将选定的连接怪兽设为当前连锁的处理对象
		Duel.SetTargetCard(tc)
	end
	-- 设置当前连锁包含从墓地移动1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的处理：检查目标连接怪兽与魔陷区空位后，从墓地选1只「海晶少女」怪兽为其装备并赋予加攻效果
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标连接怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToChain() or tc:IsFacedown() or not tc:IsLocation(LOCATION_MZONE)
		-- 检查自己魔法与陷阱区域是否已无空位，若无则终止处理
		or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向玩家发送选择要装备的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地选择1只不受「王家长眠之谷」影响的「海晶少女」怪兽
	local ec=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
	if not ec then return end
	-- 将选出的怪兽装备给目标连接怪兽，若装备失败则终止处理
	if not Duel.Equip(tp,ec,tc) then return end
	-- 被装备的「海晶少女」怪兽当作装备卡使用，且只能装备给该目标怪兽。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetLabelObject(tc)
	e1:SetValue(s.eqlimit)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	ec:RegisterEffect(e1)
	-- 装备怪兽的攻击力上升600。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(600)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	ec:RegisterEffect(e2)
end
-- 装备限制函数：仅允许装备给LabelObject中记录的目标连接怪兽
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
