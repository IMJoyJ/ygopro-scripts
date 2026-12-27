--八雲断巳剣
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己墓地有「巳剑」仪式魔法卡存在的场合，把原本卡名是「天丛云之巳剑」「布都御魂之巳剑」「天羽羽斩之巳剑」的自己场上的怪兽各1只解放才能发动。对方必须从自身的手卡·额外卡组·场上·墓地把合计8张卡除外。
local s,id,o=GetID()
-- 在卡片初始化阶段记录本卡效果文本中提及的三张特定仪式怪兽卡号：13332685、19899073、55397172；注册通常陷阱效果e1（注意第12行存在YGO107全局计数槽位冲突缺陷）
function s.initial_effect(c)
	-- 向卡片关联代码列表添加「天丛云之巳剑」「布都御魂之巳剑」「天羽羽斩之巳剑」三张卡的卡号记录
	aux.AddCodeList(c,13332685,19899073,55397172)
	-- 这个卡名的卡在1回合只能发动1张。①：自己墓地有「巳剑」仪式魔法卡存在的场合，把原本卡名是「天丛云之巳剑」「布都御魂之巳剑」「天羽羽斩之巳剑」的自己场上的怪兽各1只解放才能发动。对方必须从自身的手卡·额外卡组·场上·墓地把合计8张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 【真实缺陷 / YGO107】此处仅传入EFFECT_COUNT_CODE_OATH而未叠加卡密id（正确写法应为e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)）。经核实ocgcore effect.h:136,630、effect.cpp:167-177,677-684及field.cpp:1350-1371，EFFECT_COUNT_CODE_OATH(0x10000000)低28位为0，check_count_limit与dec_count会直接以0x10000000作为键存入core.effect_count_code[playerid]，导致本卡与全场所有同样漏写id的EFFECT_COUNT_CODE_OATH卡片共享同一个全局0号槽位，发动其中一张后本回合内会错误锁死其他同类卡的发动
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 生成检查列表s.spchecks，分别校验三张卡的原本卡名规则上是否等于13332685、19899073、55397172
s.spchecks=aux.CreateChecks(Card.IsOriginalCodeRule,{13332685,19899073,55397172})
-- 定义发动条件的墓地过滤函数：检查是否为「巳剑」字段的仪式魔法卡
function s.cfilter(c)
	return c:IsSetCard(0x1c3) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_SPELL)
end
-- ①效果的发动条件函数：确认自己墓地存在至少1张「巳剑」仪式魔法卡
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己（tp）墓地是否存在满足s.cfilter的「巳剑」仪式魔法卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- 定义解放代价的怪兽过滤函数：检查原本卡名是否为三只指定怪兽之一，且位于自己场上或为表侧表示（配合暗影敌托邦等替代解放）
function s.rlfilter(c,tp)
	return c:IsOriginalCodeRule(13332685,19899073,55397172) and (c:IsControler(tp) or c:IsFaceup())
end
-- ①效果的发动代价函数（cost）：从可解放怪兽组中按各1只选出三只指定怪兽并作为代价解放
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己（tp）可解放（非上级召唤、不含手卡）的怪兽组，排除本卡c并按s.rlfilter过滤
	local g=Duel.GetReleaseGroup(tp,false):Filter(s.rlfilter,c,tp)
	if chk==0 then return g:CheckSubGroupEach(s.spchecks) end
	-- 向自己玩家发送提示消息，提示选择要解放的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local rg=g:SelectSubGroupEach(tp,s.spchecks,false)
	-- 对使用到的额外替代解放效果（如暗影敌托邦）消耗其每回合可用次数
	aux.UseExtraReleaseCount(rg,tp)
	-- 将选中的三只怪兽以代价原因（REASON_COST）解放
	Duel.Release(rg,REASON_COST)
end
-- ①效果的发动合法性检查与操作信息函数：确认对方（1-tp）自身可以除外且其四个区域中至少有8张可按规则表侧除外的卡
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方（1-tp）场上、墓地、手卡及额外卡组全部卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_HAND+LOCATION_EXTRA)
	-- 检查对方玩家（1-tp）是否允许执行除外操作
	if chk==0 then return Duel.IsPlayerCanRemove(1-tp)
		and g:IsExists(Card.IsAbleToRemove,8,nil,1-tp,POS_FACEUP,REASON_RULE) end
	-- 登记效果处理信息：预计由对方（1-tp）从手卡·额外卡组·场上·墓地除外卡片（此处count参数写为1而非8，属轻微细节差异）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_ONFIELD+LOCATION_GRAVE)
end
-- ①效果的处理函数（activate）：再次校验对方可除外及可除外卡数不少于8张后，强制对方从中选择8张表侧除外
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若效果处理时对方玩家（1-tp）已不能执行除外操作，则直接结束处理
	if not Duel.IsPlayerCanRemove(1-tp) then return end
	-- 重新获取对方（1-tp）场上·墓地·手卡·额外卡组中可由对方按规则表侧除外的全部卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_HAND+LOCATION_EXTRA,nil,1-tp,POS_FACEUP,REASON_RULE)
	if g:GetCount()>7 then
		-- 向对方玩家（1-tp）发送提示消息，提示选择要除外的卡片
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local sg=g:Select(1-tp,8,8,nil)
		if sg:GetCount()>7 then
			-- 将对方选中的8张卡以规则原因（REASON_RULE）由对方玩家（1-tp）执行表侧除外
			Duel.Remove(sg,POS_FACEUP,REASON_RULE,1-tp)
		end
	end
end
