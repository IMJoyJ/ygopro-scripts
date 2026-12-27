--剛鬼ザ・タイラント・オーガ
-- 效果：
-- 「刚鬼」连接怪兽＋战士族·恐龙族·电子界族怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡融合召唤的场合，以最多有那些作为融合素材的「刚鬼」连接怪兽的连接标记合计数量的场上的卡为对象才能发动（连接3以上的怪兽为融合素材的场合，不能对应这个发动把作为对象的卡的效果发动）。那些卡破坏。
-- ②：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
local s,id,o=GetID()
-- 注册刚鬼 暴君食人魔的融合召唤手续、素材检查效果e0、①融合召唤成功时取对象破坏效果e1、以及②战斗时封锁对方效果发动的永续效果e2。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 指定融合召唤手续：1只「刚鬼」连接怪兽＋1只战士族·恐龙族·电子界族怪兽，允许使用融合替代素材(true)。
	aux.AddFusionProcFun2(c,s.matfilter1,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR+RACE_DINOSAUR+RACE_CYBERSE),true)
	-- 在融合召唤时执行素材检查，统计作为融合素材的「刚鬼」连接怪兽的连接标记合计数量ct，以及是否包含连接3以上的怪兽lim，并存入e0的Label。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(s.matcheck)
	c:RegisterEffect(e0)
	-- ①：这张卡融合召唤的场合，以最多有那些作为融合素材的「刚鬼」连接怪兽的连接标记合计数量的场上的卡为对象才能发动（连接3以上的怪兽为融合素材的场合，不能对应这个发动把作为对象的卡的效果发动）。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	e1:SetLabelObject(e0)
	c:RegisterEffect(e1)
	-- ②：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetValue(1)
	e2:SetCondition(s.actcon)
	c:RegisterEffect(e2)
end
-- 定义第1个融合素材过滤条件：卡名包含「刚鬼」(0xfc)的连接怪兽。
function s.matfilter1(c)
	return c:IsFusionType(TYPE_LINK) and c:IsFusionSetCard(0xfc)
end
-- 统计素材中「刚鬼」卡的连接标记总和ct，并判断素材中是否存在连接3以上的怪兽(lim=1或0)，一并记录到e0的Label中。
function s.matcheck(e,c)
	local ct=c:GetMaterial():Filter(Card.IsFusionSetCard,nil,0xfc):GetSum(Card.GetLink)
	local lim=0
	if c:GetMaterial():IsExists(s.limfilter,1,nil) then
		lim=1
	end
	e:SetLabel(ct,lim)
end
-- 判断素材怪兽的连接标记是否为3以上。
function s.limfilter(c)
	return c:IsLinkAbove(3)
end
-- 检查①效果发动条件：这张卡必须是通过融合召唤(SUMMON_TYPE_FUSION)特殊召唤出来的。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 检查①效果能否发动并处理chkc：读取e0记录的ct与lim，要求ct>0且场上存在至少1张可被选为对象的卡。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	local ct,lim=e:GetLabelObject():GetLabel()
	if chk==0 then return ct>0
		-- 检查场上是否存在至少1张满足aux.TRUE的可取对象卡。
		and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向己方客户端发送“请选择要破坏的卡”的选择提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方选择1至ct张场上的卡作为破坏对象并记录为g。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
	-- 设置操作信息：预计破坏对象卡片组g（数量为g:GetCount()）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	if lim>0 then
		g:KeepAlive()
		-- 当素材含连接3以上怪兽时，设置连锁限制，禁止双方对应此次发动把对象卡g的效果发动。
		Duel.SetChainLimit(s.limit(g))
		-- 注册用于连锁结束后释放KeepAlive卡片组g的临时效果e1。（注：第68行SetCode误用RESET_CHAIN，第72行SetReset(RESET_CHAIN)亦会在EVENT_CHAIN_END前提前删除e1，导致DeleteGroup永不执行而泄漏g）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		-- 【真实缺陷/YGO101】e1:SetCode(RESET_CHAIN)误将Reset常量RESET_CHAIN(0x80000000，effect.h:145)当作事件码传入。ocgcore永不触发0x80000000事件，本意应为EVENT_CHAIN_END(1026，effect.h:565)。更进一步，ocgcore/processor.cpp:4584会先执行reset_chain()移除带RESET_CHAIN的效果，第4593行才触发EVENT_CHAIN_END，因此第72行e1:SetReset(RESET_CHAIN)即使修正SetCode也会导致e1在事件触发前被提前移除。双重问题导致s.retop(DeleteGroup)永不执行，KeepAlive的卡片组g内存泄漏至决斗结束。
		e1:SetCode(RESET_CHAIN)
		e1:SetCountLimit(1)
		e1:SetLabelObject(g)
		e1:SetOperation(s.retop)
		e1:SetReset(RESET_CHAIN)
		-- 将释放卡片组g用的临时持续效果e1注册到己方玩家tp上（受第68行和第72行缺陷影响，实际上无法在连锁结束时正常触发s.retop）。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 返回连锁限制回调函数：若尝试连锁发动的效果卡e:GetHandler()属于对象组g则返回false，禁止对应发动。
function s.limit(g)
	return  function (e,lp,tp)
				return not g:IsContains(e:GetHandler())
			end
end
-- 释放KeepAlive卡片组g的内存。（注：因第68行SetCode(RESET_CHAIN)与第72行SetReset(RESET_CHAIN)双重问题，本回调实际永远不会被调用）
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	e:GetLabelObject():DeleteGroup()
end
-- ①效果处理：筛选仍与当前连锁保持联系的对象卡并将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的所有对象卡并筛选出仍与该连锁有效关联的卡片组g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToChain,nil)
	-- 以效果原因(REASON_EFFECT)破坏卡片组g中的全部卡。
	Duel.Destroy(g,REASON_EFFECT)
end
-- 检查②效果适用条件：这张卡正在进行战斗（自身为攻击怪兽或被攻击对象）。
function s.actcon(e)
	-- 判断当前攻击者或被攻击对象是否为这张卡自身。
	return Duel.GetAttacker()==e:GetHandler() or Duel.GetAttackTarget()==e:GetHandler()
end
