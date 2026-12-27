--竜の闘志
-- 效果：
-- ①：以这个回合特殊召唤的自己场上1只龙族怪兽为对象才能发动。这个回合，那只怪兽在同1次的战斗阶段中在通常攻击外加上可以作出最多有对方场上的这个回合特殊召唤的怪兽数量的攻击。
function c95697223.initial_effect(c)
	-- ①：以这个回合特殊召唤的自己场上1只龙族怪兽为对象才能发动。这个回合，那只怪兽在同1次的战斗阶段中在通常攻击外加上可以作出最多有对方场上的这个回合特殊召唤的怪兽数量的攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c95697223.target)
	e1:SetOperation(c95697223.activate)
	-- 【真实缺陷 / YGO400】未设置发动阶段与回合玩家条件。官方 FAQ（cid=12490）明确规定：先攻第1回合、因效果/条件无法进入战斗阶段的回合、对方回合、主要阶段2以及结束阶段均不能发动。当前速攻魔法脚本未设任何 SetCondition，会在以上全部非法时机允许空发。修正思路：补充条件函数同时检查 Duel.GetTurnPlayer()==tp 与 aux.bpcon(e,tp,eg,ep,ev,re,r,rp)——特别注意经核对 ocgcore（field.cpp:3671-3675），is_able_to_enter_bp() 本身不检查回合玩家，故仅写 aux.bpcon 仍不足以拦截对方回合发动。
	c:RegisterEffect(e1)
end
-- 定义对象过滤函数 filter：筛选表侧表示、龙族且在本回合特殊召唤（STATUS_SPSUMMON_TURN）的怪兽。
function c95697223.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsStatus(STATUS_SPSUMMON_TURN)
end
-- 定义 target 函数：校验转移对象合法性、确认自己场上有满足 filter 的对象且对方场上有本回合特召的怪兽，并选取1只自己怪兽为对象。
function c95697223.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验 if chkc 缺少 chkc:IsControler(tp) 限定，与卡文「自己场上1只龙族怪兽」及第18行单侧 Duel.IsExistingTarget(...,tp,LOCATION_MZONE,0,...) 矛盾；当受转移效果影响重新选择对象时，会错误允许选中对方场上本回合特召的龙族怪兽。修正思路：改为 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c95697223.filter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c95697223.filter(chkc) end
	-- 在 chk==0 校验阶段确认自己怪兽区存在至少1只可成为对象的本回合特召表侧龙族怪兽。
	if chk==0 then return Duel.IsExistingTarget(c95697223.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 同时确认对方怪兽区存在至少1只本回合特殊召唤的怪兽（否则官方裁定 cid=12490 规定不可发动）。
		and Duel.GetMatchingGroupCount(Card.IsStatus,tp,0,LOCATION_MZONE,nil,STATUS_SPSUMMON_TURN)>0 end
	-- 向玩家 tp 发送提示信息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家 tp 选择自己场上1只满足 filter 的怪兽作为本效果的连锁对象。
	Duel.SelectTarget(tp,c95697223.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义 activate 函数：按处理时对方场上本回合特召的怪兽数量 ct，给予对象怪兽本回合追加攻击次数效果。注：第27行未检查 tc:IsFaceup() 符合官方裁定（cid=12490 明确对象处理时变成里侧守备表示也仍适用）。
function c95697223.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的连锁对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 重新统计效果处理时对方怪兽区中本回合特殊召唤的怪兽数量 ct。
	local ct=Duel.GetMatchingGroupCount(Card.IsStatus,tp,0,LOCATION_MZONE,nil,STATUS_SPSUMMON_TURN)
	if ct>0 and tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽在同1次的战斗阶段中在通常攻击外加上可以作出最多有对方场上的这个回合特殊召唤的怪兽数量的攻击。（注册 EFFECT_EXTRA_ATTACK，数值固定为处理时的 ct，后续对方特召数量变化不会改动已生效次数，符合官方裁定 cid=12490。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(ct)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
