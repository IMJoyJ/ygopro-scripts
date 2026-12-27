--アイヴィ・シャックル
-- 效果：
-- 只要这张卡在场上存在，对方场上表侧表示存在的全部怪兽只在自己回合变成植物族。场上表侧表示存在的这张卡被对方的效果破坏送去墓地时，从自己卡组抽1张卡。
function c14730606.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上存在，对方场上表侧表示存在的全部怪兽只在自己回合变成植物族。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCode(EFFECT_CHANGE_RACE)
	e2:SetCondition(c14730606.raccon)
	e2:SetValue(RACE_PLANT)
	c:RegisterEffect(e2)
	-- 场上表侧表示存在的这张卡被对方的效果破坏送去墓地时，从自己卡组抽1张卡。（缺陷：e3 漏写了 e3:SetCategory(CATEGORY_DRAW)，但 drtg 无条件声明了 CATEGORY_DRAW 操作信息；此外 drcon 未检查 REASON_EFFECT）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(14730606,0))  --"抽卡"
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c14730606.drcon)
	e3:SetTarget(c14730606.drtg)
	e3:SetOperation(c14730606.drop)
	c:RegisterEffect(e3)
end
-- e2 的生效条件：仅在自己回合生效
function c14730606.raccon(e)
	-- 判断当前回合玩家是否为这张卡的控制者
	return Duel.GetTurnPlayer()==e:GetHandlerPlayer()
end
-- e3 的发动条件：此前在场上表侧表示、由自己控制且被对方破坏送去墓地（未额外判断 REASON_EFFECT，存在与卡文“被对方的效果破坏”略有偏差的隐患）
function c14730606.drcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
		and c:IsPreviousControler(tp) and c:IsReason(REASON_DESTROY) and rp==1-tp
end
-- e3 的发动目标：必发效果始终返回 true，设定抽卡玩家为自己、数量为 1，并声明抽卡操作信息
function c14730606.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设定当前连锁的对象玩家为效果发动者（自己）
	Duel.SetTargetPlayer(tp)
	-- 设定当前连锁的对象参数为 1（抽卡数量）
	Duel.SetTargetParam(1)
	-- 声明当前连锁将执行从卡组抽 1 张卡的操作信息（真实缺陷 [YGO316]：此处无条件声明了 CATEGORY_DRAW，但效果 e3 注册时完全省略了 SetCategory(CATEGORY_DRAW)，导致依赖效果 Category 的检测无法识别 e3 为抽卡效果，应在 e3 初始化时补上 e3:SetCategory(CATEGORY_DRAW)）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- e3 的效果处理：读取连锁信息中的目标玩家与抽卡数量并执行抽卡
function c14730606.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁获取目标玩家 p 与目标参数 d（抽卡数）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因从卡组抽 d 张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
