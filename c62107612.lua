--ディメンション・ワンダラー
-- 效果：
-- 「银河眼光子龙」的效果让怪兽从游戏中除外时，把这张卡从手卡送去墓地才能发动。给与对方基本分3000分伤害。「次元流浪士」的效果1回合只能使用1次。
function c62107612.initial_effect(c)
	-- 「银河眼光子龙」的效果让怪兽从游戏中除外时，把这张卡从手卡送去墓地才能发动。给与对方基本分3000分伤害。（脚本缺陷：e1未调用SetCategory，缺少CATEGORY_DAMAGE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(62107612,0))  --"伤害"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_REMOVE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,62107612)
	e1:SetCondition(c62107612.condition)
	e1:SetCost(c62107612.cost)
	e1:SetTarget(c62107612.target)
	e1:SetOperation(c62107612.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：因效果且由「银河眼光子龙」（93717133）的效果造成除外事件
function c62107612.condition(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0 and re and re:GetHandler():IsCode(93717133)
end
-- 发动cost：检查手卡的这张卡可以作为cost送去墓地并将其送去墓地
function c62107612.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将手卡的这张卡作为cost送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 发动前处理：将伤害对象玩家设为对方、伤害数值设为3000并声明伤害操作信息
function c62107612.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将连锁的对象玩家设置为对方
	Duel.SetTargetPlayer(1-tp)
	-- 将连锁的对象参数（伤害值）设置为3000
	Duel.SetTargetParam(3000)
	-- 声明本次效果将对对方造成3000点伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,3000)
end
-- 效果处理：读取对象玩家与伤害值并对对方造成3000点效果伤害
function c62107612.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和伤害参数d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害给与对方3000点伤害（真实缺陷YGO402：e1完全未调用SetCategory设置CATEGORY_DAMAGE；虽SetOperationInfo已声明CATEGORY_DAMAGE，但依赖Effect.GetCategory的判断会漏认该伤害效果，应补上e1:SetCategory(CATEGORY_DAMAGE)）
	Duel.Damage(p,d,REASON_EFFECT)
end
