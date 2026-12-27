--マズルフラッシュ・ドラゴン
--not fully implemented
-- 效果：
-- 龙族怪兽2只以上
-- 自己不能在这张卡所连接区让怪兽出现。
-- ①：1回合1次，这张卡所连接区有怪兽召唤·特殊召唤的场合才能发动。选这张卡所连接区1只怪兽破坏，给与对方500伤害。
-- ②：这张卡为对象的魔法·陷阱·怪兽的效果发动时，把自己场上1只怪兽解放才能发动。那个发动无效。
function c95372220.initial_effect(c)
	c:EnableReviveLimit()
	-- 设定连接召唤手续：使用至少2只龙族怪兽作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_DRAGON),2)
	-- 对应效果原文：「自己不能在这张卡所连接区让怪兽出现。」通过限制玩家必须使用非连接区的怪兽区来阻止己方在连接区放置怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_MUST_USE_MZONE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c95372220.zonelimit)
	c:RegisterEffect(e1)
	-- 对应效果原文：「①：1回合1次，这张卡所连接区有怪兽召唤·特殊召唤的场合才能发动。选这张卡所连接区1只怪兽破坏，给与对方500伤害。」注册诱发选发效果e3（响应通常召唤成功，并与e4共用同一张卡每回合1次的次数限制）。【脚本缺陷】：此处e3:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)将破坏误写为除外（CATEGORY_REMOVE），遗漏了CATEGORY_DESTROY（克隆后的e4也受影响），会导致依赖CATEGORY_DESTROY的规则检测失效且误判为除外效果，应改为CATEGORY_DESTROY+CATEGORY_DAMAGE
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(95372220,0))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e3:SetCondition(c95372220.descon)
	e3:SetTarget(c95372220.destg)
	e3:SetOperation(c95372220.desop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	-- 对应效果原文：「②：这张卡为对象的魔法·陷阱·怪兽的效果发动时，把自己场上1只怪兽解放才能发动。那个发动无效。」注册诱发即时效果e5（可在伤害步骤和伤害计算时发动）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(95372220,1))
	e5:SetCategory(CATEGORY_NEGATE)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_CHAINING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e5:SetCondition(c95372220.negcon)
	e5:SetCost(c95372220.negcost)
	e5:SetTarget(c95372220.negtg)
	e5:SetOperation(c95372220.negop)
	c:RegisterEffect(e5)
end
-- 计算己方不能使用的区域：对自身连接区掩码取反后与双方主要及额外怪兽区掩码0x7f007f按位与，仅允许使用非连接区的怪兽区
function c95372220.zonelimit(e)
	return 0x7f007f & ~e:GetHandler():GetLinkedZone()
end
-- 判定怪兽c是否位于（或曾位于）连接怪兽ec所连接区：仍在怪兽区时直接检查是否在连接组内，已离场时用离场前控制者的连接区掩码和离场前序号做位运算判断
function c95372220.cfilter(c,ec)
	if c:IsLocation(LOCATION_MZONE) then
		return ec:GetLinkedGroup():IsContains(c)
	else
		return bit.band(ec:GetLinkedZone(c:GetPreviousControler()),bit.lshift(0x1,c:GetPreviousSequence()))~=0
	end
end
-- 效果①的发动条件：检查本次事件组eg中是否存在位于（或曾位于）这张卡所连接区的怪兽
function c95372220.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c95372220.cfilter,1,nil,e:GetHandler())
end
-- 效果①的目标检查与操作信息登记：发动时确认这张卡所连接区至少有1只怪兽，并登记破坏（CATEGORY_DESTROY）和效果伤害（CATEGORY_DAMAGE）的操作信息
function c95372220.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=e:GetHandler():GetLinkedGroup()
	if chk==0 then return g:GetCount()>0 end
	-- 登记当前连锁的操作信息：预计破坏连接区卡片组g中的1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记当前连锁的操作信息：预计给予对方（1-tp）500点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
-- 效果①的效果处理：获取当前连接区的怪兽组，让发动玩家选择1只破坏；若成功破坏则给予对方500点伤害
function c95372220.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetLinkedGroup()
	-- 向发动玩家tp发送选择提示消息（HINTMSG_DESTROY），提示其选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	local tg=g:Select(tp,1,1,nil)
	if tg:GetCount()>0 then
		-- 向双方播放选中卡片组tg的选定高亮动画
		Duel.HintSelection(tg)
		-- 以效果原因破坏选中的怪兽tg并判断是否实际破坏了至少1张卡。【脚本缺陷】：此处实际调用了Duel.Destroy，且destg已登记CATEGORY_DESTROY，但e3:SetCategory（及克隆的e4）误写为CATEGORY_REMOVE+CATEGORY_DAMAGE而未包含CATEGORY_DESTROY；这会导致依赖SetCategory(CATEGORY_DESTROY)的效果判定失效（例如错误识别破坏/除外属性），正确做法是将e3:SetCategory改为CATEGORY_DESTROY+CATEGORY_DAMAGE
		if Duel.Destroy(tg,REASON_EFFECT)>0 then
			-- 给予对方玩家（1-tp）500点效果伤害
			Duel.Damage(1-tp,500,REASON_EFFECT)
		end
	end
end
-- 效果②的发动条件：自身未被战斗破坏、触发连锁的效果具有取对象标记、对象包含自身且该连锁的发动可以被无效
function c95372220.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return end
	-- 获取引发当前触发事件的连锁ev所指定的全部对象卡片组tg
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 返回对象组tg存在且包含自身c，同时连锁ev的发动可以被无效（Duel.IsChainNegatable）
	return tg and tg:IsContains(c) and Duel.IsChainNegatable(ev)
end
-- 效果②的代价过滤函数：筛选出尚未被战斗破坏的怪兽
function c95372220.costfilter(c)
	return not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
-- 效果②的发动代价：检查己方场上是否存在1只可解放且未被战斗破坏的怪兽，选择1只并解放
function c95372220.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定己方场上是否存在至少1只满足costfilter的可解放怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c95372220.costfilter,1,nil) end
	-- 让发动玩家tp从己方场上选择1只满足costfilter的可解放怪兽
	local g=Duel.SelectReleaseGroup(tp,c95372220.costfilter,1,1,nil)
	-- 以代价原因（REASON_COST）解放选中的怪兽组g
	Duel.Release(g,REASON_COST)
end
-- 效果②的目标函数：始终允许发动并登记使连锁eg的发动无效的操作信息
function c95372220.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁的操作信息：预计使触发连锁的卡片eg的发动无效（CATEGORY_NEGATE）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 效果②的效果处理：使触发连锁ev的发动无效
function c95372220.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用Duel.NegateActivation使连锁ev的发动无效
	Duel.NegateActivation(ev)
end
