--彷徨える幽霊船
-- 效果：
-- 不死族怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己的墓地·除外状态的1只5星以上的不死族怪兽为对象才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置，作为对象的怪兽特殊召唤。
-- ②：这张卡是当作永续魔法卡使用的场合，以自己场上1只5星以上的不死族怪兽为对象才能发动。持有那只怪兽的攻击力以下的攻击力的对方场上1只怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册连接召唤手续（不死族怪兽2只）、苏生限制，以及①自身移至魔陷区当作永续魔法放置并苏生墓地·除外不死族怪兽的起动效果e1，和②当作永续魔法使用时代价破坏对方低攻击力怪兽的起动效果e2
function s.initial_effect(c)
	-- 设置连接召唤手续：素材为2只不死族怪兽
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_ZOMBIE),2,2)
	c:EnableReviveLimit()
	-- ①：以自己的墓地·除外状态的1只5星以上的不死族怪兽为对象才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置，作为对象的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.mvtg)
	e1:SetOperation(s.mvop)
	c:RegisterEffect(e1)
	-- ②：这张卡是当作永续魔法卡使用的场合，以自己场上1只5星以上的不死族怪兽为对象才能发动。持有那只怪兽的攻击力以下的攻击力的对方场上1只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏怪兽"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 效果①的特殊召唤目标过滤条件：表侧表示（在墓地时视为满足）、5星以上、不死族且可按正常手续特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsLevelAbove(5) and c:IsRace(RACE_ZOMBIE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的对象检查与发动前检测：处理转移对象校验chkc，以及发动时确认存在符合条件的墓地·除外区对象、自身移离后的可用怪兽区>0且自己魔陷区有空位
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 【防御性缺陷/规范问题（YGO304）】对象转移校验仅检查了chkc在墓地或除外区且满足spfilter，未限定chkc:IsControler(tp)，与下方单侧检索自己墓地·除外区的Duel.IsExistingTarget/SelectTarget不一致。当前OCG暂无非场上卡片转对象效果，实战暂不触发，但规范上应补上chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.spfilter(chkc,e,tp) end
	-- 发动检查（chk==0）：确认自己墓地或除外区存在至少1只可成为对象且满足s.spfilter的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
		-- 同时检查这张卡离开怪兽区后自己主要怪兽区仍有至少1个空位
		and Duel.GetMZoneCount(tp,c)>0
		-- 同时检查自己魔法与陷阱区域仍有至少1个空位
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	-- 向操作玩家发送选择提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让操作玩家从自己墓地·除外区选择1只满足s.spfilter的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：预计对选中的1只对象怪兽执行特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果①的处理函数：确认本卡仍与效果关联后将其表侧表示放置到自己魔陷区，赋予其视为永续魔法卡的效果；放置成功后若对象仍有效且不受王家长眠之谷限制，则将其特殊召唤
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取效果①发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认本卡仍与效果e关联，并尝试将其以表侧表示移动到自己魔法与陷阱区域
	if c:IsRelateToEffect(e) and Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		and c:IsLocation(LOCATION_SZONE) then
		-- 这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
		-- 确认对象怪兽仍与效果e关联，且未因王家长眠之谷等效果阻止其特殊召唤
		if tc:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc) then
			-- 将对象怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 效果②的发动条件：检查这张卡当前的卡片种类是否为永续魔法卡（即当作永续魔法卡使用）
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetType()==TYPE_SPELL+TYPE_CONTINUOUS
end
-- 效果②的对象过滤条件：自己场上表侧表示、5星以上、不死族怪兽，且对方场上存在攻击力在其攻击力以下的表侧表示怪兽
function s.tgfilter(c,tp)
	return c:IsFaceup() and c:IsLevelAbove(5) and c:IsRace(RACE_ZOMBIE)
		-- 确认对方场上存在至少1只攻击力不高于该怪兽攻击力的表侧表示怪兽
		and Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil,c:GetAttack())
end
-- 效果②的破坏对象过滤条件：表侧表示且攻击力在指定值atk以下的怪兽
function s.desfilter(c,atk)
	return c:IsFaceup() and c:IsAttackBelow(atk)
end
-- 效果②的对象检查与设置：验证chkc或确认自己场上有满足条件的怪兽后，取其为对象并按其攻击力设置破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc,tp) end
	-- 发动检查（chk==0）：确认自己场上存在至少1只满足s.tgfilter的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向操作玩家发送选择提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让操作玩家从自己场上选择1只满足s.tgfilter的怪兽作为对象并取出该卡
	local tg=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
	if tg then
		-- 获取对方场上当前攻击力不高于对象怪兽攻击力的所有表侧表示怪兽卡组
		local dg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil,tg:GetAttack())
		-- 设置操作信息：预计破坏dg中满足条件的1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,0,0)
	end
end
-- 效果②的处理函数：若对象怪兽仍有效、表侧表示且为怪兽，则从对方场上选择1只攻击力不高于该怪兽攻击力的表侧表示怪兽，提示对象后将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果②发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
		-- 向操作玩家发送选择提示信息：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让操作玩家从对方场上选择1只攻击力不高于tc攻击力的表侧表示怪兽
		local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,0,LOCATION_MZONE,1,1,nil,tc:GetAttack())
		if #g>0 then
			-- 向双方显示被选为即将破坏的怪兽的选中提示动画
			Duel.HintSelection(g)
			-- 将选中的怪兽以效果为原因破坏
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
end
