--慈悲深き機械天使
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把自己的手卡·场上1只「电子化天使」仪式怪兽解放才能发动。自己从卡组抽2张，那之后选1张手卡回到卡组最下面。这张卡的发动后，直到回合结束时自己不是仪式怪兽不能特殊召唤。
function c64442155.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把自己的手卡·场上1只「电子化天使」仪式怪兽解放才能发动。自己从卡组抽2张，那之后选1张手卡回到卡组最下面。这张卡的发动后，直到回合结束时自己不是仪式怪兽不能特殊召唤。（注：e1 的 SetCategory 漏写了 CATEGORY_TODECK，见 id=18）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,64442155+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c64442155.cost)
	e1:SetTarget(c64442155.target)
	e1:SetOperation(c64442155.activate)
	c:RegisterEffect(e1)
end
-- 代价过滤函数：检查卡片是否属于「电子化天使」(0x2093) 字段，且类型为仪式怪兽（TYPE_RITUAL+TYPE_MONSTER=0x81）。
function c64442155.costfilter(c)
	return c:IsSetCard(0x2093) and c:GetType()&0x81==0x81
end
-- 效果 e1 的发动代价（Cost）函数：检查并让玩家从手卡·场上解放 1 只满足条件的「电子化天使」仪式怪兽（注：第 22 行选择提示常量误写为 HINTMSG_TODECK）。
function c64442155.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测：确认玩家 tp 的手卡·场上存在至少 1 只可作为代价解放的「电子化天使」仪式怪兽。
	if chk==0 then return Duel.CheckReleaseGroupEx(tp,c64442155.costfilter,1,REASON_COST,true,nil) end
	-- 向玩家 tp 发送选择提示（脚本缺陷：此处为解放代价选择，却误用了 HINTMSG_TODECK「请选择要返回卡组的卡」，应为 HINTMSG_RELEASE）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家 tp 从手卡·场上选择 1 只满足 costfilter 条件且可解放的「电子化天使」仪式怪兽。
	local g=Duel.SelectReleaseGroupEx(tp,c64442155.costfilter,1,1,REASON_COST,true,nil)
	-- 以代价原因（REASON_COST）将所选怪兽解放。
	Duel.Release(g,REASON_COST)
end
-- 效果 e1 的目标（Target）函数：确认玩家可效果抽 2 张卡，并登记对象玩家、抽卡数量及抽卡操作信息（注：亦未补登记 CATEGORY_TODECK 的 OperationInfo）。
function c64442155.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测：确认玩家 tp 可以因效果抽 2 张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将本次连锁的对象玩家设置为玩家 tp。
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的对象参数（抽卡数量）设置为 2。
	Duel.SetTargetParam(2)
	-- 登记连锁操作信息：玩家 tp 预计抽 2 张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 效果 e1 的处理（Operation）函数：对象玩家抽 2 张卡，随后若有可回卡组的手卡则选 1 张放回卡组最下面，最后在卡的发动场合施加直到回合结束时非仪式怪兽不能特殊召唤的限制。
function c64442155.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁设定的对象玩家 p 与抽卡数量 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因从卡组抽 d（2）张卡。
	Duel.Draw(p,d,REASON_EFFECT)
	-- 获取玩家 p 手卡中全部可以返回卡组的卡片组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,p,LOCATION_HAND,0,nil)
	if g:GetCount()>0 then
		-- 向玩家 p 发送选择提示：请选择要返回卡组的卡。
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:Select(p,1,1,nil)
		-- 将选中的 1 张手卡以效果原因放回持有者卡组最下面（SEQ_DECKBOTTOM）；[Warning / YGO402] 真实脚本缺陷：返回卡组是本效果必发的结算步骤，但发动型效果 e1 仅设置了 SetCategory(CATEGORY_DRAW)，漏掉了 CATEGORY_TODECK（且 target 中亦缺少 SetOperationInfo(0,CATEGORY_TODECK,...)），会导致依赖效果分类检测的效果无法正确识别此卡会执行回卡组操作。
		Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己不是仪式怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c64442155.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家 tp 注册上述持续至回合结束时的特殊召唤限制效果 e1。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的目标过滤函数：拦截原本类型不同时具备仪式与怪兽标志（即非仪式怪兽）的怪兽。
function c64442155.splimit(e,c)
	return c:GetOriginalType()&0x81~=0x81
end
