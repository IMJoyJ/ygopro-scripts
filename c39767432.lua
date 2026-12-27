--セベクの魔導士
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡或者这张卡所连接区的自己怪兽给与对方战斗伤害时才能发动。自己基本分回复那个数值。
-- ②：自己或对方的基本分回复的场合才能发动（伤害步骤也能发动）。双方受到1000伤害。
local s,id,o=GetID()
-- 注册卡片效果：启用苏生限制与连接召唤手续，注册自己或连接区怪兽给与战伤时回复LP的①效果（e1、e2），以及双方LP回复时给与双方1000伤害的②效果（e3）。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 为本卡添加连接召唤手续：使用2只效果怪兽作为连接素材。【真实脚本缺陷 / YGO318】素材过滤使用了通用谓词 `Card.IsType`，面对“当作效果怪兽作为连接素材”等追加素材类型效果时会漏判，应改用素材专用接口 `Card.IsLinkType`。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,2)
	-- 「①：这张卡或者这张卡所连接区的自己怪兽给与对方战斗伤害时才能发动。自己基本分回复那个数值。」（这个卡名的①的效果1回合只能使用1次；另注：`s.reccon1` 未校验给予战伤的连接区怪兽是否为自己控制，见id=6。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.reccon1)
	e1:SetTarget(s.rectg)
	e1:SetOperation(s.recop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCondition(s.reccon2)
	c:RegisterEffect(e2)
	-- 「②：自己或对方的基本分回复的场合才能发动（伤害步骤也能发动）。双方受到1000伤害。」（这个卡名的②的效果1回合只能使用1次；另注：`damcon` 和 `damtg` 存在Lua逻辑写法错误，见id=15和id=17。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"双方受到1000伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_RECOVER)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.damcon)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
end
-- 定义连接区怪兽过滤函数：判断给予战斗伤害的怪兽是否位于本卡所连接的区域 `lg` 中。
function s.recfilter(c,lg)
	return lg:IsContains(c)
end
-- 定义①效果的分支条件（e1）：判断受到战斗伤害的是对方，且造成伤害的怪兽组中存在位于本卡连接区的怪兽。注意：此处未校验 `c:IsControler(tp)`，卡文限定为「这张卡所连接区的**自己**怪兽」，若对方怪兽位于本卡连接区并给与对方战伤会误判。
function s.reccon1(e,tp,eg,ep,ev,re,r,rp)
	local lg=e:GetHandler():GetLinkedGroup()
	return ep~=tp and eg:IsExists(s.recfilter,1,nil,lg)
end
-- 定义①效果的分支条件（e2）：判断本卡自身给与对方战斗伤害。
function s.reccon2(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 定义①效果的目标与操作信息处理：将回复对象玩家设为自己、参数设为本次战斗伤害数值 `ev`，并登记回复操作信息。
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己（`tp`）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为本次造成的战斗伤害数值 `ev`。
	Duel.SetTargetParam(ev)
	-- 设置操作信息：登记自己玩家将回复 `ev` 点基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,ev)
end
-- 定义①效果的处理函数：读取连锁对象玩家和参数数值，并使该玩家回复对应数值的基本分。
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁中读取目标玩家 `p` 与回复数值参数 `d`。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因使目标玩家 `p` 回复 `d` 点基本分。
	Duel.Recover(p,d,REASON_EFFECT)
end
-- 定义②效果的发动条件。【真实脚本缺陷 / Lua逻辑错误】`return ep==tp or 1-tp` 在 Lua 中因数字 `0`/`1` 皆为真值，导致 `1-tp` 恒为真（且未与 `ep` 比较）；虽然卡文本身就是双方回复都可触发（结果上误打误撞通过），但正确写法应为 `return ep==tp or ep==1-tp` 或直接 `return true`。
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp or 1-tp
end
-- 定义②效果的目标与操作信息处理：登记双方各受到1000点效果伤害的操作信息（第64行 `SetTargetPlayer` 参数有误，见id=17）。
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁目标玩家。【真实脚本缺陷 / Lua逻辑错误】`Duel.SetTargetPlayer(tp and 1-tp)` 在 Lua 中因 `tp`（0或1）恒为真值，表达式恒等于 `1-tp` 而非“双方玩家”，与卡文「双方受到1000伤害」不符（且e3未设置 `EFFECT_FLAG_PLAYER_TARGET`）；因 `damop` 直接对双方各自调用 `Duel.Damage` 故暂未影响实际扣血，应移除误写或按 `PLAYER_ALL` 规范处理。
	Duel.SetTargetPlayer(tp and 1-tp)
	-- 将当前连锁的对象参数设置为1000。
	Duel.SetTargetParam(1000)
	-- 设置操作信息：登记双方玩家（`PLAYER_ALL`）各受到1000点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,1000)
end
-- 定义②效果的处理函数：以分段方式同时给与对方与自己各1000点效果伤害，并调用 `Duel.RDComplete()` 触发相关时点。
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因给与对方1000点伤害（`is_step=true`，等待与己方伤害一并结算）。
	Duel.Damage(1-tp,1000,REASON_EFFECT,true)
	-- 以效果原因给与自己1000点伤害（`is_step=true`，等待统一结算）。
	Duel.Damage(tp,1000,REASON_EFFECT,true)
	-- 结束分段伤害过程，正式触发战斗/效果伤害相关时点。
	Duel.RDComplete()
end
