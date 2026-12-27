--鉄巨人アイアンハンマー
-- 效果：
-- 自己场上有「异次元超能人·星斗罗宾」「野兽战士 豹人」「凤王兽 铠楼罗」存在的场合，这张卡可以从手卡特殊召唤。这张卡只要在场上表侧表示存在，不能把表示形式变更。此外，1回合1次，选择自己场上1只怪兽才能发动。这个回合，选择的怪兽可以直接攻击对方玩家。
function c79185500.initial_effect(c)
	-- 对应效果原文：“自己场上有「异次元超能人·星斗罗宾」「野兽战士 豹人」「凤王兽 铠楼罗」存在的场合，这张卡可以从手卡特殊召唤。”（不入连锁的特殊召唤规则效果；另注第34行 GetLocationCount 第三参数硬编码为 0 存在小瑕疵，详见第34行注释。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c79185500.spcon)
	c:RegisterEffect(e1)
	-- 对应效果原文：“这张卡只要在场上表侧表示存在，不能把表示形式变更。”
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
	c:RegisterEffect(e2)
	-- 对应效果原文：“此外，1回合1次，选择自己场上1只怪兽才能发动。这个回合，选择的怪兽可以直接攻击对方玩家。”（注：该起动效果仅施加本回合战阶相关的直接攻击能力，但未检测能否进入战斗阶段，存在 YGO400 裁定缺陷，详见第26行诊断。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(79185500,0))  --"直接攻击"
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(c79185500.target)
	e3:SetOperation(c79185500.operation)
	-- 【真实缺陷 / YGO400】e3 是起动效果且唯一作用是赋予目标怪兽“这个回合可以直接攻击”，但既未设置 e3:SetCondition(aux.bpcon)，也未在 target 的 chk==0 分支检测 Duel.IsAbleToEnterBP()。按 OCG 裁定，纯本回合战阶相关效果在无法进入战斗阶段的回合（先攻第1回合、受到 EFFECT_CANNOT_BP 影响跳过战阶）以及主要阶段2不可发动；当前脚本在这些时段仍可发动。正确思路：补充 e3:SetCondition(aux.bpcon) 或在 target 中检测 Duel.IsAbleToEnterBP()。
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选表侧表示且卡号等于指定密码 code 的卡。
function c79185500.spfilter(c,code)
	return c:IsFaceup() and c:IsCode(code)
end
-- 特殊召唤手续条件函数：确认自己怪兽区有空位，且自己场上同时表侧存在三只指定的怪兽（80208158/16796157/43791861）。
function c79185500.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否有可用空位（小瑕疵：第三参数 uplayer 硬编码为 0 而非 tp 或省略，对玩家1来说会按玩家0视角检查区域限制，且常规写法应使用 >0 而非 ~=0）。
	return Duel.GetLocationCount(tp,LOCATION_MZONE,0)~=0
		-- 检查自己场上（含魔陷区）是否存在表侧表示的「异次元超能人·星斗罗宾」（80208158）。
		and Duel.IsExistingMatchingCard(c79185500.spfilter,tp,LOCATION_ONFIELD,0,1,nil,80208158)
		-- 检查自己场上（含魔陷区）是否存在表侧表示的「野兽战士 豹人」（16796157）。
		and Duel.IsExistingMatchingCard(c79185500.spfilter,tp,LOCATION_ONFIELD,0,1,nil,16796157)
		-- 检查自己场上（含魔陷区）是否存在表侧表示的「凤王兽 铠楼罗」（43791861）。
		and Duel.IsExistingMatchingCard(c79185500.spfilter,tp,LOCATION_ONFIELD,0,1,nil,43791861)
end
-- 效果③的目标检查与取对象函数：校验自己怪兽区存在至少1只表侧表示怪兽并选择1只作为对象。
function c79185500.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsFaceup() and chkc:IsLocation(LOCATION_MZONE) end
	-- 发动条件检查：确认自己怪兽区存在至少1只表侧表示的可取对象怪兽（缺陷：此处未检测 Duel.IsAbleToEnterBP()）。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家发送选择提示信息“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只表侧表示怪兽作为本次效果对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果③的处理函数：若目标怪兽仍表侧表示且与效果关联，则赋予其本回合可以直接攻击的能力。
function c79185500.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的当前连锁对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 对应效果原文：“这个回合，选择的怪兽可以直接攻击对方玩家。”（赋予目标怪兽不可被无效、持续至本回合结束或离场/里侧重置的 EFFECT_DIRECT_ATTACK 效果。）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
