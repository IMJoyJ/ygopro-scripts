--アビスティング－トリアイナ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这个卡名的③的效果1回合只能使用1次。
-- ①：从自己的手卡·墓地把1只「海皇」怪兽或「水精鳞」怪兽特殊召唤，把这张卡装备。
-- ②：装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。
-- ③：把墓地的这张卡除外，以自己的墓地·除外状态的最多3只鱼族·海龙族·水族怪兽为对象才能发动。那些怪兽回到卡组。
local s,id,o=GetID()
-- 初始化卡片效果：注册发动时特召「海皇」/「水精鳞」怪兽并装备本卡的①效果（e1）、代替装备怪兽破坏的②效果（e2），以及墓地除外回收最多3只鱼/海龙/水族怪兽的③效果（e3）
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从自己的手卡·墓地把1只「海皇」怪兽或「水精鳞」怪兽特殊召唤，把这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。（注意：目标函数s.destg存在真实的YGO312缺陷，缺少not tg:IsReason(REASON_REPLACE)校验，详见第63行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：把墓地的这张卡除外，以自己的墓地·除外状态的最多3只鱼族·海龙族·水族怪兽为对象才能发动。那些怪兽回到卡组。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o)
	-- ③效果的发动代价：把墓地的这张卡除外（使用通用aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
end
-- ①效果的特召过滤器：筛选属于「水精鳞」（0x74）或「海皇」（0x77）字段且能以常规方式特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x74,0x77) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标函数：检查自己怪兽区是否有空位且手卡·墓地存在可特召对象，并登记特殊召唤与装备操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己的手卡·墓地是否存在满足s.spfilter的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记从自己的手卡·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	-- 登记将本卡装备给特殊召唤怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备对象限制函数：只允许装备给本效果的拥有者（即特召出来的那只怪兽）
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ①效果的处理函数：检查空位后从手卡·墓地选1只怪兽特召并将本卡装备给它，同时为本卡注册装备对象限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区是否有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己的手卡·墓地选择1只满足s.spfilter且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若怪兽存在且特殊召唤成功，则将本卡作为装备卡装备给该怪兽
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 and Duel.Equip(tp,c,tc) then
		-- 为本卡注册装备对象限制效果，限定只能装备给这只被特召的怪兽，离场或变为里侧时重置
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		c:RegisterEffect(e1)
	end
end
-- ②效果的破坏代替目标函数：检查本卡能送墓、未处于预定破坏状态且装备怪兽即将被战斗或效果破坏。【真实缺陷 YGO312】：缺少对破坏原因是否为REASON_REPLACE的排除校验；由于本效果是EFFECT_TYPE_EQUIP，被代替破坏的对象是装备怪兽tg而非本卡c，因此准确缺陷是漏写了not tg:IsReason(REASON_REPLACE)（而非诊断消息泛称的not c:IsReason(REASON_REPLACE)）。若装备怪兽本身是作为其他卡的破坏代替而被破坏（REASON_EFFECT+REASON_REPLACE），OCG规则禁止嵌套/链式破坏代替，但本脚本会误判为可再次代替送墓；应在条件中补上not tg:IsReason(REASON_REPLACE)
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
	if chk==0 then return c:IsAbleToGrave() and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
		and tg and tg:IsReason(REASON_BATTLE+REASON_EFFECT) end
	-- 弹出询问框，让玩家选择是否把这张卡送去墓地代替破坏
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- ②效果的破坏代替处理函数：以效果+代替原因把这张卡送去墓地
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以REASON_EFFECT+REASON_REPLACE原因将本卡送去墓地以代替装备怪兽被破坏
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
-- ③效果的回收过滤器：筛选表侧表示（含墓地及表侧除外）的鱼族·海龙族·水族且能回到卡组的怪兽
function s.tdfilter(c)
	return c:IsFaceupEx() and c:IsRace(RACE_AQUA+RACE_FISH+RACE_SEASERPENT) and c:IsAbleToDeck()
end
-- ③效果的目标函数：校验转移对象并选择自己墓地·除外状态的1～3只满足条件的怪兽作为对象，登记回卡组操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查自己墓地·除外状态是否存在至少1只满足s.tdfilter的怪兽（排除正在作为代价除外的本卡自身）
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler()) end
	-- 提示自己选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己的墓地·除外状态选择1～3只满足条件的怪兽设为当前连锁对象
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,3,nil)
	-- 登记将这些对象怪兽返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- ③效果的处理函数：获取仍与连锁相关联的对象怪兽并将它们洗切回卡组
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与本效果相关联的所有对象卡
	local g=Duel.GetTargetsRelateToChain()
	if g:GetCount()>0 then
		-- 以效果原因将关联的对象怪兽返回持有者卡组并洗切
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
